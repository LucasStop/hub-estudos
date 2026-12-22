import Foundation
@testable import HubEstudos
import SwiftData
import Testing

private actor FakeNotifications: NotificationScheduling {
    private(set) var pending: [Reminder] = []
    private(set) var requests = 0
    private var current: NotificationAccess = .notAsked

    func access() async -> NotificationAccess { current }

    func requestAccess() async {
        requests += 1
        current = .granted
    }

    func replaceAll(with reminders: [Reminder]) async { pending = reminders }
}

@MainActor
struct LibraryTests {
    private let fake = FakeNotifications()
    private let library: Library
    private let due = Date.now.addingTimeInterval(10 * 86_400)

    init() throws {
        library = Library(container: try Store.container(inMemory: true), notifications: fake)
    }

    private func count<Model: PersistentModel>(_ type: Model.Type) throws -> Int {
        try library.context.fetchCount(FetchDescriptor<Model>())
    }

    private func first() throws -> Deadline {
        try #require(try library.context.fetch(FetchDescriptor<Deadline>()).first)
    }

    /// Regression: the library must keep the database alive for the pending reschedule.
    @Test func reschedulesAfterTheCallerDropsTheContainer() async throws {
        let owner = Library(container: try Store.container(inMemory: true), notifications: fake)
        owner.save(nil, title: "Lista", due: due, subject: owner.addSubject(named: "Redes"))
        await owner.sync().value
        #expect(await fake.pending.count == 2)
    }

    @Test func rejectsBlankNamesAndMissingSubject() throws {
        #expect(library.addSubject(named: "   ") == nil)
        let subject = try #require(library.addSubject(named: " Redes "))
        #expect(subject.name == "Redes")
        #expect(!library.save(nil, title: " ", due: due, subject: subject))
        #expect(!library.save(nil, title: "Lista", due: due, subject: nil))
        #expect(try count(Deadline.self) == 0)
    }

    @Test func deletingASubjectRemovesItsDeadlinesAndReminders() async throws {
        let networks = library.addSubject(named: "Redes")
        let data = library.addSubject(named: "Dados")
        library.save(nil, title: "A", due: due, subject: networks)
        library.save(nil, title: "B", due: due, subject: data)
        library.delete(try #require(networks))
        await library.sync().value
        #expect(try count(Deadline.self) == 1)
        #expect(await fake.pending.map(\.title) == ["B", "B"])
    }

    @Test func editingReschedulesWithoutDuplicatesAndCompletingCancels() async throws {
        let subject = library.addSubject(named: "Redes")
        library.save(nil, title: "Lista", due: due, subject: subject)
        library.save(try first(), title: "Lista 2", due: due.addingTimeInterval(86_400), subject: subject)
        await library.sync().value
        #expect(await fake.pending.map(\.title) == ["Lista 2", "Lista 2"])
        #expect(await fake.requests == 1)

        library.complete(try first())
        await library.sync().value
        #expect(await fake.pending.isEmpty)
        #expect(try count(Deadline.self) == 1)
    }

    @Test func deletingADeadlineCancelsItsReminders() async throws {
        let subject = library.addSubject(named: "Redes")
        library.save(nil, title: "Lista", due: due, subject: subject)
        library.delete(try first())
        await library.sync().value
        #expect(await fake.pending.isEmpty)
    }

    @Test func reopeningBringsTheRemindersBack() async throws {
        library.save(nil, title: "Lista", due: due, subject: library.addSubject(named: "Redes"))
        library.complete(try first())
        await library.sync().value
        #expect(await fake.pending.isEmpty)
        library.reopen(try first())
        await library.sync().value
        #expect(await fake.pending.count == 2)
    }

    @Test func widgetIntentCompletesOnlyThatDeadline() throws {
        let subject = library.addSubject(named: "Redes")
        library.save(nil, title: "A", due: due, subject: subject)
        library.save(nil, title: "B", due: due.addingTimeInterval(86_400), subject: subject)
        let all = try library.context.fetch(FetchDescriptor<Deadline>())
        let target = try #require(all.first { $0.title == "A" })
        try CompleteDeadlineIntent.complete(target.uuid, in: library.context)
        #expect(Planner.open(all).map(\.title) == ["B"])
        #expect(Planner.done(all).map(\.title) == ["A"])
    }

    @Test func adoptsWhatAnotherContainerCompleted() async throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "store")
        let app = Library(container: try Store.container(url: url), notifications: fake)
        app.save(nil, title: "A", due: due, subject: app.addSubject(named: "Redes"))
        let mine = try #require(try app.context.fetch(FetchDescriptor<Deadline>()).first)
        let widget = try Store.container(url: url)
        try CompleteDeadlineIntent.complete(mine.uuid, in: ModelContext(widget))
        app.adoptWidgetCompletions()
        await app.sync().value
        #expect(mine.isDone)
        #expect(await fake.pending.isEmpty)
    }
}
