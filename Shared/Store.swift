import Foundation
import SwiftData

enum Store {
    static let group = "group.br.com.lucasstopinski.HubEstudos"
    static let versionKey = "schemaVersion"
    static let version = 2

    /// Named store: the widget spike left an incompatible `default.store` in the group.
    private static var named: ModelConfiguration {
        ModelConfiguration("Prazos", groupContainer: .identifier(group))
    }

    static var fileURL: URL { named.url }

    private static var groupDefaults: UserDefaults? { UserDefaults(suiteName: group) }

    static func container(inMemory: Bool = false, url: URL? = nil) throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV2.self)
        let configuration = if inMemory {
            ModelConfiguration(UUID().uuidString, schema: schema, isStoredInMemoryOnly: true)
        } else {
            ModelConfiguration(schema: schema, url: url ?? fileURL)
        }
        return try ModelContainer(for: schema, migrationPlan: Migrations.self, configurations: configuration)
    }

    /// Only the app migrates: copies the V1 database aside, opens in V2 and records the version.
    static func openForApp(url: URL? = nil, defaults: UserDefaults? = nil) throws -> ModelContainer {
        let store = url ?? fileURL
        let defaults = defaults ?? groupDefaults
        if defaults?.integer(forKey: versionKey) != version {
            try backUpVersion1(of: store)
        }
        let container = try container(url: store)
        defaults?.set(version, forKey: versionKey)
        return container
    }

    /// `nil` until the app has migrated: opening earlier could migrate from the widget process.
    static func containerForWidget(url: URL? = nil, defaults: UserDefaults? = nil) throws -> ModelContainer? {
        guard (defaults ?? groupDefaults)?.integer(forKey: versionKey) == version else { return nil }
        return try container(url: url)
    }

    /// Copies into a temporary folder and renames it, so `backup-v1` is either complete or absent.
    /// An existing copy is never overwritten. Without a database there is nothing to copy.
    private static func backUpVersion1(of store: URL) throws {
        let files = FileManager.default
        guard files.fileExists(atPath: store.path) else { return }
        let folder = store.deletingLastPathComponent()
        let backup = folder.appending(path: "backup-v1")
        var isDirectory: ObjCBool = false
        if files.fileExists(atPath: backup.path, isDirectory: &isDirectory), isDirectory.boolValue { return }
        let staging = folder.appending(path: "backup-v1.tmp")
        try? files.removeItem(at: staging)
        try files.createDirectory(at: staging, withIntermediateDirectories: false)
        for suffix in ["", "-wal", "-shm"] where files.fileExists(atPath: store.path + suffix) {
            let name = store.lastPathComponent + suffix
            try files.copyItem(atPath: store.path + suffix, toPath: staging.appending(path: name).path)
        }
        try files.moveItem(at: staging, to: backup)
    }
}
