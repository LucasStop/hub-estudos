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

enum SchemaV2: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(2, 0, 0) }
    static var models: [any PersistentModel.Type] { [Subject.self, Deadline.self, Card.self] }

    @Model
    final class Subject {
        var name: String
        var colorIndex: Int
        @Relationship(deleteRule: .cascade, inverse: \Deadline.subject)
        var deadlines: [Deadline] = []
        @Relationship(deleteRule: .cascade, inverse: \Card.subject)
        var cards: [Card] = []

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

    @Model
    final class Card {
        @Attribute(.unique) var cardID: String
        var front: String
        var back: String
        /// Index of the card in the last file that carried it.
        var position: Int
        var easeHundredths: Int = 250
        var repetitions: Int = 0
        var intervalDays: Int = 0
        /// `nil` means never studied.
        var nextReview: Date?
        var subject: Subject?

        init(cardID: String, front: String, back: String, position: Int, subject: Subject?) {
            self.cardID = cardID
            self.front = front
            self.back = back
            self.position = position
            self.subject = subject
        }
    }
}

enum Migrations: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [SchemaV1.self, SchemaV2.self] }
    static var stages: [MigrationStage] {
        [.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV2.self)]
    }
}

typealias Subject = SchemaV2.Subject
typealias Deadline = SchemaV2.Deadline
typealias Card = SchemaV2.Card

extension SchemaV2.Deadline: Dated {}
