import CoreData
import Foundation
@testable import HubEstudos
import SwiftData
import Testing

private struct Row: Equatable {
    let uuid: UUID
    let title: String
    let due: Date
    let isDone: Bool
    let subject: String
    let color: Int
}

@MainActor
struct MigrationTests {
    private let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    private let suite = "tests.\(UUID().uuidString)"
    private var store: URL { folder.appending(path: "Prazos.store") }
    private var backup: URL { folder.appending(path: "backup-v1/Prazos.store") }

    private func defaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: suite))
    }

    private func version1() throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV1.self)
        return try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: store))
    }

    /// Two subjects with open and finished deadlines, written the way the shipped app does.
    private func seedVersion1() throws -> [Row] {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let container = try version1()
        let context = container.mainContext
        let networks = SchemaV1.Subject(name: "Redes", colorIndex: 0)
        let data = SchemaV1.Subject(name: "Banco de Dados", colorIndex: 1)
        context.insert(networks)
        context.insert(data)
        for (index, subject) in [networks, networks, data, data].enumerated() {
            let due = Date(timeIntervalSince1970: 1_800_000_000 + Double(index) * 3600)
            let deadline = SchemaV1.Deadline(title: "Entrega \(index)", due: due, subject: subject)
            deadline.isDone = index.isMultiple(of: 2)
            context.insert(deadline)
        }
        try context.save()
        return try context.fetch(FetchDescriptor<SchemaV1.Deadline>(sortBy: [SortDescriptor(\.title)])).map {
            Row(
                uuid: $0.uuid, title: $0.title, due: $0.due, isDone: $0.isDone,
                subject: $0.subject?.name ?? "", color: $0.subject?.colorIndex ?? -1
            )
        }
    }

    private func entities(at url: URL) throws -> Set<String> {
        let metadata = try NSPersistentStoreCoordinator.metadataForPersistentStore(type: .sqlite, at: url)
        let hashes = try #require(metadata[NSStoreModelVersionHashesKey] as? [String: Any])
        return Set(hashes.keys)
    }

    @Test func migratesAVersion1StoreWithoutLosingAnything() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        let before = try seedVersion1()
        #expect(before.count == 4)
        #expect(try Store.containerForWidget(url: store, defaults: defaults()) == nil)

        let container = try Store.openForApp(url: store, defaults: defaults())
        let context = container.mainContext
        let after = try context.fetch(FetchDescriptor<Deadline>(sortBy: [SortDescriptor(\.title)])).map {
            Row(
                uuid: $0.uuid, title: $0.title, due: $0.due, isDone: $0.isDone,
                subject: $0.subject?.name ?? "", color: $0.subject?.colorIndex ?? -1
            )
        }
        #expect(after == before)
        #expect(try context.fetchCount(FetchDescriptor<Subject>()) == 2)
        #expect(try defaults().integer(forKey: Store.versionKey) == 2)
        #expect(try Store.containerForWidget(url: store, defaults: defaults()) != nil)

        let subject = try #require(try context.fetch(FetchDescriptor<Subject>()).first)
        context.insert(Card(cardID: "a", front: "f", back: "v", position: 0, subject: subject))
        try context.save()
        #expect(try context.fetchCount(FetchDescriptor<Card>()) == 1)

        #expect(try entities(at: store) == ["Subject", "Deadline", "Card"])
        #expect(try entities(at: backup) == ["Subject", "Deadline"])
        let schema = Schema(versionedSchema: SchemaV1.self)
        let copy = try ModelContainer(for: schema, configurations: ModelConfiguration(schema: schema, url: backup))
        #expect(try copy.mainContext.fetchCount(FetchDescriptor<SchemaV1.Deadline>()) == 4)
    }

    @Test func aFreshInstallStartsInVersion2WithoutACopy() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        _ = try Store.openForApp(url: store, defaults: defaults())
        _ = try Store.openForApp(url: store, defaults: defaults())
        #expect(try entities(at: store).contains("Card"))
        #expect(!FileManager.default.fileExists(atPath: backup.path))
    }

    @Test func doesNotMigrateWhenTheCopyFails() throws {
        defer { try? FileManager.default.removeItem(at: folder) }
        _ = try seedVersion1()
        // A file where the backup folder goes makes the final rename fail.
        try Data().write(to: folder.appending(path: "backup-v1"))
        #expect(throws: (any Error).self) { try Store.openForApp(url: store, defaults: defaults()) }
        #expect(try defaults().integer(forKey: Store.versionKey) == 0)
        #expect(try entities(at: store) == ["Subject", "Deadline"])
    }
}
