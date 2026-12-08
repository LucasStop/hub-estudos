import Foundation
import SwiftData

enum Store {
    static let group = "group.br.com.lucasstopinski.HubEstudos"

    /// Named store: the widget spike left an incompatible `default.store` in the group.
    static func container(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: SchemaV1.self)
        let configuration = inMemory
            ? ModelConfiguration(UUID().uuidString, schema: schema, isStoredInMemoryOnly: true)
            : ModelConfiguration("Prazos", schema: schema, groupContainer: .identifier(group))
        return try ModelContainer(for: schema, configurations: configuration)
    }
}
