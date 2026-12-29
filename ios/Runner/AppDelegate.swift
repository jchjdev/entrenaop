import Flutter
import UIKit
import UserNotifications
import StoreKit
import firebase_messaging
import device_health

// La hoja general permite gestionar ambas renovaciones si hay dos grupos.
enum SubscriptionManagement {
  static func singleGroup(_ groups: [String?]) -> String? {
    guard let first = groups.first ?? nil, !first.isEmpty,
          groups.allSatisfy({ $0 == first }) else { return nil }
    return first
  }

  @available(iOS 15.0, *)
  @MainActor static func present(in scene: UIWindowScene) async throws {
    if #available(iOS 17.0, *) {
      var groups: [String?] = []
      for await item in StoreKit.Transaction.currentEntitlements {
        guard case .verified(let transaction) = item else {
          groups.append(nil)
          break
        }
        if transaction.productType == .autoRenewable {
          groups.append(transaction.subscriptionGroupID)
        }
      }
      if let group = singleGroup(groups) {
        do {
          try await AppStore.showManageSubscriptions(in: scene, subscriptionGroupID: group)
          return
        } catch {
          // Si StoreKit no puede abrir ese grupo, conservar la vía general.
        }
      }
    }
    try await AppStore.showManageSubscriptions(in: scene)
  }
}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var workoutVibration: WorkoutVibration?
  private var phoneRunLocation: PhoneRunLocation?
  private var toolClock: ToolClockLiveActivity?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    DeviceHealthBackgroundDelivery.prepareAtLaunch()
    FLTFirebaseMessagingPlugin.configureNotificationCenterDelegate()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ProSubscriptions") {
      let channel = FlutterMethodChannel(
        name: "es.entrenaop/subscriptions", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        if call.method == "hasActiveAppleSubscription" {
          guard let products = call.arguments as? [String], !products.isEmpty else {
            result(FlutterError(code: "subscription_products_unavailable", message: nil, details: nil))
            return
          }
          Task { @MainActor in
            for await entitlement in StoreKit.Transaction.currentEntitlements {
              switch entitlement {
              case .verified(let transaction), .unverified(let transaction, _):
                if products.contains(transaction.productID) {
                  result(true)
                  return
                }
              }
            }
            result(false)
          }
          return
        }
        if call.method == "isVerifiedSandbox" {
          Task { @MainActor in
            guard #available(iOS 16.0, *) else {
              result(false)
              return
            }
            do {
              let verification = try await AppTransaction.shared
              if case .verified(let transaction) = verification {
                result(transaction.environment == .sandbox)
              } else {
                result(false)
              }
            } catch {
              result(false)
            }
          }
          return
        }
        guard call.method == "manage" else {
          result(FlutterMethodNotImplemented)
          return
        }
        Task { @MainActor in
          guard #available(iOS 15.0, *),
            let scene = UIApplication.shared.connectedScenes
              .compactMap({ $0 as? UIWindowScene })
              .first(where: { $0.activationState == .foregroundActive }) else {
            result(FlutterError(code: "subscription_management_unavailable", message: nil, details: nil))
            return
          }
          do {
            try await SubscriptionManagement.present(in: scene)
            result(nil)
          } catch {
            result(FlutterError(code: "subscription_management_failed", message: error.localizedDescription, details: nil))
          }
        }
      }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NotificationBadge") {
      let channel = FlutterMethodChannel(
        name: "es.entrenaop/notification_badge", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        guard call.method == "setCount", let count = call.arguments as? Int, count >= 0 else {
          result(FlutterMethodNotImplemented)
          return
        }
        if #available(iOS 16.0, *) {
          UNUserNotificationCenter.current().setBadgeCount(count)
        } else {
          UIApplication.shared.applicationIconBadgeNumber = count
        }
        result(nil)
      }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PhoneRunLocation") {
      phoneRunLocation = PhoneRunLocation(messenger: registrar.messenger())
    }
    if #available(iOS 16.2, *),
      let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WorkoutLockScreen") {
      let activity = StrengthWorkoutLiveActivity()
      let channel = FlutterMethodChannel(
        name: "es.entrenaop/workout_lock_screen", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "show":
          if let data = call.arguments as? [String: Any] { activity.show(data) }
          result(true)
        case "clear":
          if let executionId = call.arguments as? String { activity.clear(executionId) }
          result(nil)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "WorkoutVibration") {
      workoutVibration = WorkoutVibration(messenger: registrar.messenger())
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ClockScreen") {
      let channel = FlutterMethodChannel(
        name: "es.entrenaop/clock_screen", binaryMessenger: registrar.messenger())
      channel.setMethodCallHandler { call, result in
        guard call.method == "setEnabled", let enabled = call.arguments as? Bool else {
          result(FlutterMethodNotImplemented)
          return
        }
        UIApplication.shared.isIdleTimerDisabled = enabled
        result(nil)
      }
    }
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ToolClock") {
      toolClock = ToolClockLiveActivity(messenger: registrar.messenger())
    }
  }
}
