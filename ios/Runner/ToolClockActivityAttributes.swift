import ActivityKit
import Foundation

struct ToolClockIntervals: Codable, Hashable {
  let preparation: Int
  let work: Int
  let rest: Int
  let rounds: Int

  func workInterval(round: Int, startingAt start: Date) -> ClosedRange<Date> {
    let workStart = start.addingTimeInterval(Double(preparation + (round - 1) * (work + rest)))
    return workStart...workStart.addingTimeInterval(Double(work))
  }

  func restInterval(round: Int, startingAt start: Date) -> ClosedRange<Date>? {
    guard rest > 0, round < rounds else { return nil }
    let restStart = workInterval(round: round, startingAt: start).upperBound
    return restStart...restStart.addingTimeInterval(Double(rest))
  }
}

@available(iOS 16.2, *)
struct ToolClockActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    let startedAt: Date
    let totalEndsAt: Date?
    let intervals: ToolClockIntervals?
  }

  let label: String
  let mode: String
}
