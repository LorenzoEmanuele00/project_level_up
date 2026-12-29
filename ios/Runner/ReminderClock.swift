import Flutter
import UserNotifications

/// Keeps the pending reminders at their local wall clock time in any time zone.
///
/// flutter_local_notifications (23.2.0, pinned in pubspec.yaml) always puts a
/// time zone in its calendar triggers, which pins them to an instant. A trigger
/// without one, and without a calendar (it carries a zone too), follows the
/// zone of the device, with the app closed too.
enum ReminderClock {
  /// Key of `userInfo` the plugin puts in its own requests.
  private static let pluginKey = "NotificationId"

  /// The same request on a trigger without a time zone, at the wall time its
  /// instant has in `zone`. Nil when there is nothing to do: the request is
  /// already like that, is not of the plugin, or its time is past.
  static func floating(
    _ request: UNNotificationRequest, in zone: TimeZone = .current
  ) -> UNNotificationRequest? {
    guard
      request.content.userInfo[pluginKey] != nil,
      let trigger = request.trigger as? UNCalendarNotificationTrigger,
      trigger.dateComponents.timeZone != nil,
      let date = trigger.nextTriggerDate()
    else { return nil }

    // The fields of the calendar of the device, which the system reads them
    // with: none is attached to the components.
    var calendar = Calendar.current
    calendar.timeZone = zone
    let components = calendar.dateComponents(
      [.era, .year, .month, .day, .hour, .minute, .second], from: date)
    // The same identifier replaces the pending request.
    return UNNotificationRequest(
      identifier: request.identifier,
      content: request.content,
      trigger: UNCalendarNotificationTrigger(
        dateMatching: components, repeats: trigger.repeats))
  }

  /// Applies `floating` to every pending request, then calls `completion` on
  /// the main thread with the first failure, if any.
  static func floatPending(
    of center: UNUserNotificationCenter = .current(),
    completion: @escaping (Error?) -> Void
  ) {
    center.getPendingNotificationRequests { requests in
      let group = DispatchGroup()
      let failures = DispatchQueue(label: "reminder-clock")
      var failure: Error?
      for request in requests.compactMap({ floating($0) }) {
        group.enter()
        center.add(request) { error in
          // Like the plugin, ignore the errors of the notification domain
          // (notifications not allowed).
          if let error, (error as NSError).domain != UNErrorDomain {
            failures.sync { failure = failure ?? error }
          }
          group.leave()
        }
      }
      group.notify(queue: .main) { completion(failure) }
    }
  }

  /// Answers the Dart gateway.
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "levelup/reminder_clock", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "floatPendingReminders" else {
        result(FlutterMethodNotImplemented)
        return
      }
      floatPending { error in
        result(
          error.map {
            FlutterError(code: "reminder_clock", message: $0.localizedDescription, details: nil)
          })
      }
    }
  }
}
