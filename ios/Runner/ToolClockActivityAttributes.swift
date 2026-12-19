import ActivityKit
import Foundation

@available(iOS 16.2, *)
struct ToolClockActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    let startedAt: Date
    let totalEndsAt: Date?
    let phase: String?
    let phaseEndsAt: Date?
    let publishedAt: Date
  }

  let label: String
  let mode: String
}
