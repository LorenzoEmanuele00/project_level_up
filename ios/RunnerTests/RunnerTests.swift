import UserNotifications
import XCTest

@testable import Runner

class RunnerTests: XCTestCase {
  private let utc = TimeZone(identifier: "UTC")!
  private let rome = TimeZone(identifier: "Europe/Rome")!
  private let tokyo = TimeZone(identifier: "Asia/Tokyo")!
  private var savedZone: TimeZone!

  override func setUp() {
    savedZone = NSTimeZone.default
    NSTimeZone.default = rome
  }

  override func tearDown() {
    NSTimeZone.default = savedZone
  }

  private func date(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, in zone: TimeZone) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    return calendar.date(
      from: DateComponents(year: year, month: month, day: day, hour: hour))!
  }

  /// A pending request as the plugin builds it: the instant, pinned to UTC.
  private func pinned(
    _ instant: Date, userInfo: [String: Any] = ["NotificationId": 7, "payload": "p"]
  ) -> UNNotificationRequest {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = utc
    let components = calendar.dateComponents(
      [.calendar, .year, .month, .day, .hour, .minute, .second, .timeZone], from: instant)
    let content = UNMutableNotificationContent()
    content.title = "Title"
    content.body = "Body"
    content.userInfo = userInfo
    return UNNotificationRequest(
      identifier: "7", content: content,
      trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false))
  }

  private func trigger(_ request: UNNotificationRequest?) -> UNCalendarNotificationTrigger? {
    request?.trigger as? UNCalendarNotificationTrigger
  }

  func testRemovesTheZoneAndKeepsTheRest() throws {
    let request = pinned(date(2100, 6, 1, 8, in: rome))

    let floating = try XCTUnwrap(ReminderClock.floating(request, in: rome))

    let components = try XCTUnwrap(trigger(floating)).dateComponents
    XCTAssertNil(components.timeZone)
    // A calendar carries a zone of its own, which would pin the trigger again.
    XCTAssertNil(components.calendar)
    XCTAssertEqual(components.hour, 8)
    XCTAssertEqual(components.day, 1)
    XCTAssertEqual(floating.identifier, "7")
    XCTAssertEqual(floating.content.title, "Title")
    XCTAssertEqual(floating.content.body, "Body")
    XCTAssertEqual(floating.content.userInfo["NotificationId"] as? Int, 7)
    XCTAssertEqual(floating.content.userInfo["payload"] as? String, "p")
    XCTAssertEqual(trigger(floating)?.repeats, false)
  }

  func testFollowsTheWallClockInAnotherZone() throws {
    let request = pinned(date(2100, 6, 1, 8, in: rome))
    let floating = try XCTUnwrap(ReminderClock.floating(request, in: rome))

    NSTimeZone.default = tokyo

    XCTAssertEqual(trigger(floating)?.nextTriggerDate(), date(2100, 6, 1, 8, in: tokyo))
  }

  func testKeepsTheWallClockAcrossDaylightSaving() throws {
    let request = pinned(date(2100, 12, 1, 20, in: rome))

    let floating = ReminderClock.floating(request, in: rome)

    XCTAssertEqual(trigger(floating)?.dateComponents.hour, 20)
    XCTAssertEqual(trigger(floating)?.nextTriggerDate(), date(2100, 12, 1, 20, in: rome))
  }

  func testAFloatingRequestIsLeftAlone() throws {
    let floating = try XCTUnwrap(
      ReminderClock.floating(pinned(date(2100, 6, 1, 8, in: rome)), in: rome))

    XCTAssertNil(ReminderClock.floating(floating, in: tokyo))
  }

  func testAPastRequestIsNotMoved() {
    XCTAssertNil(ReminderClock.floating(pinned(date(2000, 6, 1, 8, in: rome)), in: tokyo))
  }

  func testARequestOfSomeoneElseIsLeftAlone() {
    let request = pinned(date(2100, 6, 1, 8, in: rome), userInfo: [:])

    XCTAssertNil(ReminderClock.floating(request, in: rome))
  }
}
