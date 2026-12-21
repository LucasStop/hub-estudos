import Foundation
@testable import HubEstudos
import SwiftData
import Testing

/// Fictitious decks only.
private struct Entry {
    let id: String
    let front: String
    let back: String

    init(_ id: String, _ front: String, _ back: String) {
        self.id = id
        self.front = front
        self.back = back
    }
}

private func json(_ decks: [(String, [Entry])], version: Int = 1) throws -> Data {
    try JSONSerialization.data(withJSONObject: [
        "formatVersion": version,
        "extra": "ignorado",
        "decks": decks.map { deck in
            [
                "subject": deck.0,
                "cards": deck.1.map { ["id": $0.id, "front": $0.front, "back": $0.back] }
            ] as [String: Any]
        }
    ])
}

@MainActor
struct ImportTests {
    private let library: Library

    init() throws {
        library = Library(container: try Store.container(inMemory: true), notifications: SilentNotifications())
    }

    @discardableResult
    private func load(_ decks: [(String, [Entry])]) throws -> ImportSummary {
        try library.apply(DeckFile(data: json(decks)))
    }

    private func cards() throws -> [Card] {
        try library.context.fetch(FetchDescriptor<Card>(sortBy: [SortDescriptor(\.cardID)]))
    }

    private func subjects() throws -> [Subject] {
        try library.context.fetch(FetchDescriptor<Subject>(sortBy: [SortDescriptor(\.colorIndex)]))
    }

    @Test func reimportKeepsProgressAndAbsentCards() throws {
        let zorvan = "Astronomia Fictícia"
        let first = try load([(zorvan, [.init("a", "Luas?", "Três"), .init("b", " Céu? ", "Verde")])])
        #expect(first == ImportSummary(added: 2))
        let progress = SM2.State(easeHundredths: 260, repetitions: 3, intervalDays: 15, nextReview: .distantFuture)
        try cards()[0].review = progress
        try library.context.save()

        let changed = [Entry("a", "Quantas luas?", "Três"), Entry("c", "Anéis?", "Um")]
        let again = try load([("astronomia ficticia", changed)])
        #expect(again == ImportSummary(added: 1, updated: 1))
        #expect(try cards().map(\.front) == ["Quantas luas?", "Céu?", "Anéis?"])
        #expect(try cards()[0].review == progress)
        #expect(try subjects().count == 1)

        #expect(try load([(zorvan, [.init("b", "Céu?", "Verde")])]) == ImportSummary(unchanged: 1))
    }

    @Test func movesACardBetweenSubjectsAndJoinsRepeatedDecks() throws {
        try load([("Redes", [.init("a", "f", "v")]), ("REDES", [.init("b", "f", "v")])])
        #expect(try subjects().map(\.name) == ["Redes"])
        #expect(try load([("Dados", [.init("a", "f", "v")])]) == ImportSummary(updated: 1))
        #expect(try cards().map { $0.subject?.name } == ["Dados", "Redes"])
        #expect(try subjects().map(\.colorIndex) == [0, 1])
    }

    @Test func amongHomonymsACardStaysAndANewOneGoesToTheFirst() throws {
        library.addSubject(named: "Redes")
        let second = try #require(library.addSubject(named: "redes"))
        library.context.insert(Card(cardID: "a", front: "f", back: "v", position: 0, subject: second))
        try library.context.save()
        try load([("Redes", [.init("a", "f", "v"), .init("b", "f", "v")])])
        #expect(try cards().map { $0.subject?.colorIndex } == [1, 0])
    }

    @Test func deletingASubjectRemovesOnlyItsCardsAndDeadlines() throws {
        try load([("Redes", [.init("a", "f", "v")]), ("Dados", [.init("b", "f", "v")])])
        let networks = try subjects()[0]
        library.save(nil, title: "Lista", due: .now, subject: networks)
        library.delete(networks)
        #expect(try cards().map(\.cardID) == ["b"])
        #expect(try library.context.fetchCount(FetchDescriptor<Deadline>()) == 0)
    }

    @Test func everyInvalidFileIsRefusedWithoutWriting() throws {
        let good = Entry("ok", "f", "v")
        let cases: [(Data, DeckFile.Failure)] = [
            (Data("nada".utf8), .invalid),
            (Data(#"{"formatVersion":1}"#.utf8), .invalid),
            (Data(#"{"formatVersion":1,"decks":[{"subject":"R","cards":[{"id":"a"}]}]}"#.utf8), .invalid),
            (Data(#"{"formatVersion":2}"#.utf8), .unsupportedVersion),
            (Data(count: DeckFile.maxBytes + 1), .tooLarge),
            (try json([("R", (0...DeckFile.maxCards).map { Entry("\($0)", "f", "v") })]), .tooLarge),
            (try json([]), .empty),
            (try json([("R", [good]), ("S", [])]), .empty),
            (try json([(" ", [good])]), .unnamedDeck(position: 1)),
            (try json([("R", [good, .init("b", " ", "v")])]), .invalidCard(subject: "R", position: 2, field: "front")),
            (try json([("R", [.init("b", "f", "")])]), .invalidCard(subject: "R", position: 1, field: "back")),
            (try json([("R", [.init("á", "f", "v")])]), .invalidCard(subject: "R", position: 1, field: "id")),
            (
                try json([("R", [.init(String(repeating: "x", count: 65), "f", "v")])]),
                .invalidCard(subject: "R", position: 1, field: "id")
            ),
            (try json([("R", [good]), ("S", [good])]), .duplicateID("ok"))
        ]
        for (data, failure) in cases {
            #expect(throws: failure) { try library.apply(DeckFile(data: data)) }
        }
        #expect(try cards().isEmpty)
        #expect(try subjects().isEmpty)
    }

    @Test func savesEveryAnswer() throws {
        try load([("Redes", [.init("a", "f", "v")])])
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        try library.answer(try cards()[0], grade: .good, now: now, calendar: .current)
        library.context.rollback()
        #expect(try cards()[0].repetitions == 1)
    }

    @Test func readsFromAFileAndReportsAMissingOne() throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID()).json")
        #expect(throws: DeckFile.Failure.unreadable) { try DeckFile(contentsOf: url) }
        try json([("R", [.init("a", "f", "v")])]).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        #expect(try DeckFile(contentsOf: url).decks.count == 1)
    }
}
