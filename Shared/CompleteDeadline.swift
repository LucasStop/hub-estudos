import AppIntents
import Foundation
import SwiftData
import UserNotifications

/// The circle of the widget. Runs in the widget process, so it only touches a database the app already migrated.
struct CompleteDeadlineIntent: AppIntent {
    static let title: LocalizedStringResource = "Concluir entrega"
    static let isDiscoverable = false

    @Parameter(title: "Entrega") var id: String

    init() {}

    init(id: UUID) {
        self.id = id.uuidString
    }

    func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: id), let container = try Store.containerForWidget() else { return .result() }
        try Self.complete(uuid, in: ModelContext(container))
        // Best effort from the extension; the app reschedules everything when it comes to the front.
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["\(uuid.uuidString)-48", "\(uuid.uuidString)-24"])
        _ = await center.pendingNotificationRequests().count
        return .result()
    }

    static func complete(_ uuid: UUID, in context: ModelContext) throws {
        let match = FetchDescriptor<Deadline>(predicate: #Predicate { $0.uuid == uuid })
        for deadline in try context.fetch(match) {
            deadline.isDone = true
        }
        try context.save()
    }
}
