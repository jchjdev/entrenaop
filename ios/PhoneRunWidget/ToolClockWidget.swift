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
          phase(context)
        }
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
          phase(context)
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
  private func phase(_ context: ActivityViewContext<ToolClockActivityAttributes>) -> some View {
    // Al vencer la fase, el reloj total sigue siendo fiable sin otro update.
    if let end = context.state.totalEndsAt, end <= Date() {
      Text("Terminado").font(.caption.weight(.semibold))
    } else if !context.isStale, let name = context.state.phase, let end = context.state.phaseEndsAt,
      end > context.state.publishedAt {
      VStack(alignment: .trailing, spacing: 3) {
        Text(name).font(.caption.weight(.semibold)).lineLimit(2)
        WorkoutCountdown(interval: context.state.publishedAt...end)
          .font(.headline).frame(width: 74, alignment: .trailing)
      }
    } else if context.attributes.mode == "intervals" {
      Text("Cambios de fase por aviso").font(.caption).foregroundStyle(.white.opacity(0.75))
    }
  }
}
