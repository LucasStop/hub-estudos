import Foundation
import Observation
import SwiftData
import WidgetKit

/// Every write goes through here: save, reschedule reminders, reload the widget.
@MainActor
@Observable
final class Library {
    /// Held strongly: SwiftData traps when a context outlives its container.
    let container: ModelContainer
    var context: ModelContext { container.mainContext }
    private let notifications: any NotificationScheduling
    private(set) var access: NotificationAccess = .notAsked
    var errorMessage: String?
    @ObservationIgnored private var syncTask: Task<Void, Never>?

    init(container: ModelContainer, notifications: any NotificationScheduling) {
        self.container = container
        self.notifications = notifications
    }

    @discardableResult
    func addSubject(named name: String) -> Subject? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let count = (try? context.fetchCount(FetchDescriptor<Subject>())) ?? 0
        let subject = Subject(name: trimmed, colorIndex: count)
        context.insert(subject)
        return commit() ? subject : nil
    }

    func delete(_ subject: Subject) {
        context.delete(subject)
        commit()
    }

    /// Creates the deadline, or updates `existing`. Returns false when invalid or not saved.
    @discardableResult
    func save(_ existing: Deadline?, title: String, due: Date, subject: Subject?) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let subject else { return false }
        if let existing {
            existing.title = trimmed
            existing.due = due
            existing.subject = subject
        } else {
            context.insert(Deadline(title: trimmed, due: due, subject: subject))
        }
        return commit(askAccess: true)
    }

    func complete(_ deadline: Deadline) {
        deadline.isDone = true
        commit()
    }

    /// Back to the open list; `commit` reschedules the reminders still in the future.
    func reopen(_ deadline: Deadline) {
        deadline.isDone = false
        commit()
    }

    func delete(_ deadline: Deadline) {
        context.delete(deadline)
        commit()
    }

    /// The widget completes in another process and the main context does not see it: a fresh context does.
    /// One way only, because the widget never reopens.
    func adoptWidgetCompletions() {
        let done = FetchDescriptor<Deadline>(predicate: #Predicate { $0.isDone })
        guard let stored = try? ModelContext(container).fetch(done) else { return }
        let ids = Set(stored.map(\.uuid))
        let local = (try? context.fetch(FetchDescriptor<Deadline>())) ?? []
        let stale = local.filter { !$0.isDone && ids.contains($0.uuid) }
        guard !stale.isEmpty else { return }
        for deadline in stale { deadline.isDone = true }
        commit()
    }

    /// Reschedules in order, so an older run never adds reminders after a newer one.
    @discardableResult
    func sync(askAccess: Bool = false) -> Task<Void, Never> {
        let previous = syncTask
        let task = Task { [notifications] in
            await previous?.value
            if askAccess, await notifications.access() == .notAsked {
                await notifications.requestAccess()
            }
            access = await notifications.access()
            await notifications.replaceAll(with: ReminderPlan.make(openSources(), now: .now))
        }
        syncTask = task
        return task
    }

    private func openSources() -> [ReminderSource] {
        let all = (try? context.fetch(FetchDescriptor<Deadline>())) ?? []
        return Planner.open(all).map {
            ReminderSource(id: $0.uuid, title: $0.title, subject: $0.subject?.name ?? "", due: $0.due)
        }
    }

    @discardableResult
    private func commit(askAccess: Bool = false) -> Bool {
        do {
            try context.save()
        } catch {
            context.rollback()
            errorMessage = "Não foi possível salvar. Tente de novo."
            return false
        }
        WidgetCenter.shared.reloadAllTimelines()
        sync(askAccess: askAccess)
        return true
    }
}
