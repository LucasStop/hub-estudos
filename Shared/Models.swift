import Foundation
import SwiftData

enum SchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [Subject.self, Deadline.self] }

    @Model
    final class Subject {
        var name: String
        var colorIndex: Int
        @Relationship(deleteRule: .cascade, inverse: \Deadline.subject)
        var deadlines: [Deadline] = []

        init(name: String, colorIndex: Int) {
            self.name = name
            self.colorIndex = colorIndex
        }
    }

    @Model
    final class Deadline {
        var uuid: UUID
        var title: String
        var due: Date
        var isDone: Bool
        var subject: Subject?

        init(title: String, due: Date, subject: Subject?) {
            self.uuid = UUID()
            self.title = title
            self.due = due
            self.isDone = false
            self.subject = subject
        }
    }
}

typealias Subject = SchemaV1.Subject
typealias Deadline = SchemaV1.Deadline

extension SchemaV1.Deadline: Dated {}
