import ActivityKit
import SwiftUI
import WidgetKit

struct ToolClockWidget: Widget {
  private let orange = Color(red: 1, green: 0.54, blue: 0.31)

  var body: some WidgetConfiguration {
    ActivityConfiguration(for: ToolClockActivityAttributes.self) { context in
      VStack(alignment: .leading, spacing: 8) {
        HStack {
          Label(context.attributes.label, systemImage: icon(context))
            .font(.headline)
          Spacer()
          if context.attributes.mode == "intervals" {
            Text("Total restante").font(.caption).foregroundStyle(.white.opacity(0.75))
          }
        }
        HStack(alignment: .center) {
          mainTime(context)
            .font(.system(size: 38, weight: .heavy, design: .rounded))
            .foregroundStyle(orange)
            .frame(width: 150, alignment: .leading)
          Spacer()
          intervalDetails(context)
        }
        roundProgress(context)
      }
      .padding(.horizontal, 16)
      .padding(.vertical, 12)
      .foregroundStyle(.white)
      .activityBackgroundTint(Color(red: 0.075, green: 0.08, blue: 0.095))
      .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Label(context.attributes.label, systemImage: icon(context))
        }
        DynamicIslandExpandedRegion(.trailing) {
          mainTime(context).frame(width: 80, alignment: .trailing)
            .font(.headline).foregroundStyle(orange)
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(alignment: .leading, spacing: 6) {
            intervalDetails(context)
            roundProgress(context)
          }
        }
      } compactLeading: {
        Image(systemName: icon(context))
      } compactTrailing: {
        mainTime(context).frame(width: 65, alignment: .trailing)
          .font(.caption.weight(.semibold))
      } minimal: {
        Image(systemName: icon(context))
      }
    }
  }

  private func icon(_ context: ActivityViewContext<ToolClockActivityAttributes>) -> String {
    context.attributes.mode == "stopwatch" ? "stopwatch" : "timer"
  }

  @ViewBuilder
  private func mainTime(_ context: ActivityViewContext<ToolClockActivityAttributes>) -> some View {
    if let end = context.state.totalEndsAt {
      Text(timerInterval: context.state.startedAt...max(context.state.startedAt, end), countsDown: true)
        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
    } else {
      Text(context.state.startedAt, style: .timer)
        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.6)
    }
  }

  @ViewBuilder
  private func intervalDetails(_ context: ActivityViewContext<ToolClockActivityAttributes>) -> some View {
    if let intervals = context.state.intervals {
      VStack(alignment: .trailing, spacing: 3) {
        Text(intervals.rounds == 1 ? "1 ronda" : "\(intervals.rounds) rondas")
          .font(.headline)
        Text("Trabajo · \(duration(intervals.work))")
          .font(.caption).foregroundStyle(orange)
        if intervals.rest > 0, intervals.rounds > 1 {
          Text("Descanso · \(duration(intervals.rest))")
            .font(.caption).foregroundStyle(.white.opacity(0.75))
        }
      }
    }
  }

  @ViewBuilder
  private func roundProgress(_ context: ActivityViewContext<ToolClockActivityAttributes>) -> some View {
    if let intervals = context.state.intervals,
      intervals.rounds > 0, intervals.work > 0, intervals.rest >= 0 {
      if intervals.rounds <= 10 {
        // Cada tramo tiene un progreso nativo independiente. El sistema lo llena
        // al llegar a sus fechas, incluso sin ejecutar la app en segundo plano.
        HStack(spacing: 5) {
          ForEach(1...intervals.rounds, id: \.self) { round in
            let work = intervals.workInterval(round: round, startingAt: context.state.startedAt)
            let rest = intervals.restInterval(round: round, startingAt: context.state.startedAt)
            VStack(spacing: 3) {
              Text("\(round)").font(.caption2).foregroundStyle(.white.opacity(0.75))
                .accessibilityLabel("Ronda \(round)")
              HStack(spacing: 2) {
                timedProgress(work, color: orange)
                if let rest = rest {
                  timedProgress(rest, color: .white.opacity(0.75))
                }
              }
              phaseTime(work, color: orange)
              if intervals.rest > 0, intervals.rounds > 1 {
                if let rest = rest {
                  phaseTime(rest, color: .white.opacity(0.75))
                } else {
                  Text("—").font(.caption2).foregroundStyle(.white.opacity(0.55))
                }
              }
            }
            .accessibilityElement(children: .combine)
            .frame(maxWidth: .infinity)
          }
        }
      } else if let end = context.state.totalEndsAt, end > context.state.startedAt {
        timedProgress(context.state.startedAt...end, color: orange)
          .accessibilityLabel("Progreso de la tanda")
      }
    }
  }

  private func phaseTime(_ interval: ClosedRange<Date>, color: Color) -> some View {
    Text(timerInterval: interval, countsDown: true, showsHours: false)
      .font(.system(size: 10, weight: .semibold, design: .monospaced))
      .lineLimit(1)
      .minimumScaleFactor(0.65)
      .multilineTextAlignment(.center)
      .foregroundStyle(color)
      .frame(maxWidth: .infinity)
  }

  private func timedProgress(_ interval: ClosedRange<Date>, color: Color) -> some View {
    ProgressView(timerInterval: interval, countsDown: false) {
      EmptyView()
    } currentValueLabel: {
      EmptyView()
    }
    .progressViewStyle(.linear)
    .tint(color)
  }

  private func duration(_ seconds: Int) -> String {
    if seconds < 60 { return "\(seconds) s" }
    return "\(seconds / 60):" + String(format: "%02d", seconds % 60)
  }
}
