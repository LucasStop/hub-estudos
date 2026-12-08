import Foundation
import UserNotifications

struct Reminder: Equatable, Sendable {
    let id: String
    let title: String
    let body: String
    let fireDate: Date
}

struct ReminderSource: Sendable {
    let id: UUID
    let title: String
    let subject: String
    let due: Date
}

enum ReminderPlan {
    /// 48h and 24h before each deadline, only in the future, capped at what iOS keeps pending.
    static func make(_ sources: [ReminderSource], now: Date) -> [Reminder] {
        let all = sources.flatMap { source in
            [48, 24].compactMap { hours -> Reminder? in
                let fireDate = source.due.addingTimeInterval(Double(-hours) * 3_600)
                guard fireDate > now else { return nil }
                return Reminder(
                    id: "\(source.id.uuidString)-\(hours)",
                    title: source.title,
                    body: "\(source.subject): faltam \(hours)h",
                    fireDate: fireDate
                )
            }
        }
        return Array(all.sorted { $0.fireDate < $1.fireDate }.prefix(Planner.maxPendingReminders))
    }
}

enum NotificationAccess: Sendable {
    case notAsked, granted, denied
}

protocol NotificationScheduling: Sendable {
    func access() async -> NotificationAccess
    func requestAccess() async
    func replaceAll(with reminders: [Reminder]) async
}

struct SystemNotifications: NotificationScheduling {
    func access() async -> NotificationAccess {
        switch await UNUserNotificationCenter.current().notificationSettings().authorizationStatus {
        case .notDetermined: .notAsked
        case .denied: .denied
        default: .granted
        }
    }

    func requestAccess() async {
        _ = try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
    }

    func replaceAll(with reminders: [Reminder]) async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        for reminder in reminders {
            let content = UNMutableNotificationContent()
            content.title = reminder.title
            content.body = reminder.body
            content.sound = .default
            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second], from: reminder.fireDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger))
        }
    }
}

/// Used by tests, previews and UI tests: never touches the system.
struct SilentNotifications: NotificationScheduling {
    var current: NotificationAccess = .granted
    func access() async -> NotificationAccess { current }
    func requestAccess() async {}
    func replaceAll(with reminders: [Reminder]) async {}
}
