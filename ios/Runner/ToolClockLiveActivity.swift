import ActivityKit
import Flutter
import UIKit
import UserNotifications
import Darwin

/// Los avisos se programan con el sistema para las fases que cruzan el bloqueo.
@MainActor
final class ToolClockLiveActivity {
  private struct Event: Decodable {
    let at: Int
    let phase: String?
    let cue: String?
  }

  private struct Plan: Decodable {
    let mode: String
    let label: String
    let total: Int
    let elapsed: Int
    var sound: Bool
    var haptics: Bool
    let events: [Event]
  }

  private let center = UNUserNotificationCenter.current()
  private var plan: Plan?
  private var startedAt: TimeInterval = 0
  private var activity: AnyObject?
  private var pendingActivity: Task<Void, Never>?
  private var pendingNotices: Task<Void, Never>?
  private var backgrounded = false
  private var generation = 0
  private let prefix = "entrenaop.tool-clock."
  private let noticeSession = UUID().uuidString
  private var noticeIDs: [String] = []
  private var sounds: [String: UNNotificationSound] = [:]

  init(messenger: FlutterBinaryMessenger) {
    if #available(iOS 16.2, *) {
      let previous = Activity<ToolClockActivityAttributes>.activities
      pendingActivity = Task {
        for item in previous { await item.end(nil, dismissalPolicy: .immediate) }
      }
    }
    // Un cierre anterior puede haber dejado avisos programados en el sistema.
    Task {
      let ownPrefix = prefix + noticeSession
      let pending = (await center.pendingNotificationRequests()).map(\.identifier)
      let delivered = (await center.deliveredNotifications()).map { $0.request.identifier }
      center.removePendingNotificationRequests(withIdentifiers: pending.filter { $0.hasPrefix(prefix) && !$0.hasPrefix(ownPrefix) })
      center.removeDeliveredNotifications(withIdentifiers: delivered.filter { $0.hasPrefix(prefix) && !$0.hasPrefix(ownPrefix) })
    }
    let channel = FlutterMethodChannel(name: "es.entrenaop/tool_clock", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "start":
        guard let raw = call.arguments as? String,
          let data = raw.data(using: .utf8),
          let plan = try? JSONDecoder().decode(Plan.self, from: data) else {
          result(FlutterError(code: "invalid_clock", message: "Reloj inválido", details: nil))
          return
        }
        self.start(plan)
        result(nil)
      case "background":
        if let preferences = call.arguments as? [String: Bool] {
          self.plan?.sound = preferences["sound"] == true
          self.plan?.haptics = preferences["haptics"] == true
        }
        self.backgrounded = true
        self.scheduleNotices()
        result(nil)
      case "foreground":
        self.backgrounded = false
        self.cancelNotices()
        self.refresh()
        result(self.plan == nil ? nil : self.elapsed())
      case "refresh":
        self.refresh()
        result(nil)
      case "clear":
        self.clear()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func monotonicSeconds() -> TimeInterval {
    var timebase = mach_timebase_info_data_t()
    mach_timebase_info(&timebase)
    return Double(mach_continuous_time()) * Double(timebase.numer) / Double(timebase.denom) / 1_000_000_000
  }

  private func elapsed() -> Int {
    let milliseconds = max(0, Int((Self.monotonicSeconds() - startedAt) * 1000))
    if let plan = plan, plan.mode != "stopwatch" { return min(milliseconds, plan.total) }
    return milliseconds
  }

  private func start(_ plan: Plan) {
    clear()
    self.plan = plan
    startedAt = Self.monotonicSeconds() - Double(plan.elapsed) / 1000
    refresh()
    if plan.mode != "stopwatch" {
      prepareSounds()
      Task {
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .notDetermined {
          _ = try? await center.requestAuthorization(options: [.alert, .sound])
        }
      }
    }
  }

  private func clear() {
    plan = nil
    backgrounded = false
    cancelNotices()
    if #available(iOS 16.2, *) {
      enqueueActivity {
        if let current = self.activity as? Activity<ToolClockActivityAttributes> {
          self.activity = nil
          await current.end(nil, dismissalPolicy: .immediate)
        }
      }
    }
  }

  private func refresh() {
    guard #available(iOS 16.2, *), let plan = plan else { return }
    let milliseconds = elapsed()
    let now = Date()
    let start = now.addingTimeInterval(-Double(milliseconds) / 1000)
    let totalEnd = plan.mode == "stopwatch" ? nil : start.addingTimeInterval(Double(plan.total) / 1000)
    let phase = plan.events.last(where: { $0.at <= milliseconds && $0.phase != nil })?.phase
    let next = plan.events.first(where: { $0.at > milliseconds && $0.phase != nil })
    let phaseEnd = next.map { start.addingTimeInterval(Double($0.at) / 1000) }
    let state = ToolClockActivityAttributes.ContentState(
      startedAt: start, totalEndsAt: totalEnd, phase: phase,
      phaseEndsAt: phaseEnd, publishedAt: now)
    let content = ActivityContent(state: state, staleDate: phaseEnd ?? totalEnd)
    enqueueActivity {
      if let current = self.activity as? Activity<ToolClockActivityAttributes>,
        current.activityState == .active || current.activityState == .stale {
        await current.update(content)
      } else if UIApplication.shared.applicationState != .background,
        ActivityAuthorizationInfo().areActivitiesEnabled {
        self.activity = try? Activity.request(
          attributes: ToolClockActivityAttributes(label: plan.label, mode: plan.mode),
          content: content, pushType: nil)
      }
    }
  }

  private func enqueueActivity(_ operation: @escaping @MainActor () async -> Void) {
    let previous = pendingActivity
    pendingActivity = Task {
      await previous?.value
      await operation()
    }
  }

  private func cancelNotices() {
    generation += 1
    pendingNotices?.cancel()
    // También retira los avisos entregados que pertenecen a la tanda anterior.
    center.removePendingNotificationRequests(withIdentifiers: noticeIDs)
    center.removeDeliveredNotifications(withIdentifiers: noticeIDs)
    noticeIDs = []
  }

  private func prepareSounds() {
    guard sounds.isEmpty,
      let library = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first else { return }
    let destination = library.appendingPathComponent("Sounds", isDirectory: true)
    let source = Bundle.main.bundleURL.appendingPathComponent("Frameworks/App.framework/flutter_assets/assets/audio/workout")
    try? FileManager.default.createDirectory(at: destination, withIntermediateDirectories: true)
    for name in ["preparation", "start", "halfway", "finish"] {
      let file = destination.appendingPathComponent("entrenaop-clock-\(name).wav")
      if !FileManager.default.fileExists(atPath: file.path) {
        try? FileManager.default.copyItem(at: source.appendingPathComponent("\(name).wav"), to: file)
      }
      if FileManager.default.fileExists(atPath: file.path) {
        sounds[name] = UNNotificationSound(named: UNNotificationSoundName(rawValue: file.lastPathComponent))
      }
    }
  }

  private func scheduleNotices() {
    cancelNotices()
    guard let plan = plan, plan.mode != "stopwatch" else { return }
    let currentGeneration = generation
    var backgroundTask = UIBackgroundTaskIdentifier.invalid
    backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "Programar avisos del reloj") {
      if self.generation == currentGeneration { self.pendingNotices?.cancel() }
      if backgroundTask != .invalid {
        UIApplication.shared.endBackgroundTask(backgroundTask)
        backgroundTask = .invalid
      }
    }
    pendingNotices = Task {
      defer {
        if backgroundTask != .invalid {
          UIApplication.shared.endBackgroundTask(backgroundTask)
          backgroundTask = .invalid
        }
      }
      let settings = await center.notificationSettings()
      guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional,
        !Task.isCancelled, self.generation == currentGeneration, self.backgrounded else { return }
      let existing = await center.pendingNotificationRequests()
      let available = max(0, min(64, 64 - existing.filter { !$0.identifier.hasPrefix(prefix) }.count))
      guard available > 0 else { return }
      let timestamp = elapsed()
      let future = plan.events.filter { $0.at > timestamp && $0.phase != nil }
      var selected = Array(future.prefix(available))
      // Reserva el final incluso si la tanda supera el límite de avisos de iOS.
      if let last = future.last, selected.last?.at != last.at {
        selected[available - 1] = last
      }
      // Si quedan huecos, programa también los avisos de preparación y mitad.
      let extra = plan.events.filter { $0.at > timestamp && $0.phase == nil && $0.cue != nil }
      selected.append(contentsOf: extra.prefix(available - selected.count))
      selected.sort { $0.at < $1.at }
      noticeIDs = selected.indices.map { "\(prefix)\(noticeSession).\(currentGeneration).\($0)" }
      for (index, event) in selected.enumerated() {
        guard !Task.isCancelled, self.generation == currentGeneration, self.backgrounded else { return }
        let remaining = Double(event.at - elapsed()) / 1000
        if remaining <= 0 { continue }
        let content = UNMutableNotificationContent()
        content.title = plan.label
        content.body = event.phase ?? (event.cue == "halfway" ? "Mitad del trabajo" : "Prepárate")
        if event.phase != nil, let next = plan.events.first(where: { $0.at > event.at && $0.phase != nil }) {
          let seconds = (next.at - event.at) / 1000
          content.body += " · \(seconds / 60):" + String(format: "%02d", seconds % 60)
        }
        if plan.sound {
          let sound = event.cue == "workStarted" ? "start" : event.cue == "halfway" ? "halfway" : event.cue == "preparationTick" ? "preparation" : "finish"
          content.sound = sounds[sound] ?? .default
        }
        let id = "\(prefix)\(noticeSession).\(currentGeneration).\(index)"
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(1, remaining), repeats: false)
        try? await center.add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        if Task.isCancelled || self.generation != currentGeneration {
          center.removePendingNotificationRequests(withIdentifiers: [id])
          return
        }
      }
    }
  }
}
