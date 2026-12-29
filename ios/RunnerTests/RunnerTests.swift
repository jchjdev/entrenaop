import CoreHaptics
import XCTest
@testable import Runner

class RunnerTests: XCTestCase {

  func testSubscriptionManagementOnlyNarrowsAnUnambiguousGroup() {
    XCTAssertEqual(SubscriptionManagement.singleGroup(["general"]), "general")
    XCTAssertEqual(SubscriptionManagement.singleGroup(["special", "special"]), "special")
    XCTAssertNil(SubscriptionManagement.singleGroup([]))
    XCTAssertNil(SubscriptionManagement.singleGroup([""]))
    XCTAssertNil(SubscriptionManagement.singleGroup(["general", "special"]))
    XCTAssertNil(SubscriptionManagement.singleGroup(["general", nil]))
    XCTAssertNil(SubscriptionManagement.singleGroup([nil, "special"]))
  }

  func testEveryCueIsFiniteAndShort() throws {
    for cue in ["preparationTick", "workEndingTick", "halfway", "tenSecondsRemaining",
                "workStarted", "workFinished", "restFinished"] {
      let pattern = try WorkoutVibration.pattern(for: cue)
      XCTAssertGreaterThan(pattern.duration, 0)
      XCTAssertLessThanOrEqual(pattern.duration, 0.5)
    }
  }

  func testFinishHasTwoSeparateHapticPulsesWithoutAudio() throws {
    for cue in ["workFinished", "restFinished"] {
      let pattern = try WorkoutVibration.pattern(for: cue)
      XCTAssertEqual(pattern.duration, 0.420, accuracy: 0.0001)
      let exported = try pattern.exportDictionary()
      let entries = try XCTUnwrap(exported[.pattern] as? [[String: Any]])
      let events = try entries.map { try XCTUnwrap($0["Event"] as? [String: Any]) }
      XCTAssertEqual(events.count, 2)
      XCTAssertEqual(events[0]["EventType"] as? String, "HapticContinuous")
      XCTAssertEqual(events[1]["EventType"] as? String, "HapticContinuous")
      XCTAssertEqual(try XCTUnwrap(events[0]["Time"] as? Double), 0, accuracy: 0.0001)
      XCTAssertEqual(try XCTUnwrap(events[1]["Time"] as? Double), 0.260, accuracy: 0.0001)
    }
  }

  func testUnknownCueIsRejected() {
    XCTAssertThrowsError(try WorkoutVibration.pattern(for: "unknown"))
  }

  func testIntervalProgressUsesWholeScheduleEvenAfterPreparation() throws {
    let start = Date(timeIntervalSince1970: 0)
    let plan = ToolClockIntervals(preparation: 3, work: 10, rest: 20, rounds: 8)
    XCTAssertEqual(plan.workInterval(round: 1, startingAt: start),
                   start.addingTimeInterval(3)...start.addingTimeInterval(13))
    XCTAssertEqual(plan.restInterval(round: 1, startingAt: start),
                   start.addingTimeInterval(13)...start.addingTimeInterval(33))
    XCTAssertEqual(plan.workInterval(round: 4, startingAt: start),
                   start.addingTimeInterval(93)...start.addingTimeInterval(103))
    XCTAssertEqual(plan.workInterval(round: 8, startingAt: start).upperBound,
                   start.addingTimeInterval(223))
    XCTAssertNil(plan.restInterval(round: 8, startingAt: start))

    let restored = try JSONDecoder().decode(ToolClockIntervals.self, from: JSONEncoder().encode(plan))
    XCTAssertEqual(restored, plan)
  }

  func testIntervalProgressWithoutRest() {
    let start = Date(timeIntervalSince1970: 0)
    let plan = ToolClockIntervals(preparation: 0, work: 15, rest: 0, rounds: 3)
    XCTAssertEqual(plan.workInterval(round: 2, startingAt: start),
                   start.addingTimeInterval(15)...start.addingTimeInterval(30))
    XCTAssertNil(plan.restInterval(round: 1, startingAt: start))
    XCTAssertNil(plan.restInterval(round: 3, startingAt: start))
  }
}
