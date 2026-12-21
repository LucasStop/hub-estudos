import Foundation
import SwiftData

struct ImportSummary: Equatable {
    var added = 0
    var updated = 0
    var unchanged = 0
}

extension Library {
    /// Applies a validated file in a single save. Progress is never touched, absent cards stay,
    /// and neither reminders nor the widget change.
    func apply(_ file: DeckFile) throws -> ImportSummary {
        var summary = ImportSummary()
        do {
            var subjects = try context.fetch(FetchDescriptor<Subject>(sortBy: [SortDescriptor(\.colorIndex)]))
            var existing: [String: Card] = [:]
            for card in try context.fetch(FetchDescriptor<Card>()) {
                existing[card.cardID] = card
            }
            var position = 0
            for deck in file.decks {
                var matches = subjects.filter { Self.sameName($0.name, deck.subject) }
                if matches.isEmpty {
                    let subject = Subject(name: deck.subject, colorIndex: subjects.count)
                    context.insert(subject)
                    subjects.append(subject)
                    matches = [subject]
                }
                for entry in deck.cards {
                    // Looked up first: the automatic upsert of a unique attribute would reset progress.
                    if let card = existing[entry.id] {
                        let stays = matches.contains { $0 === card.subject }
                        let changed = card.front != entry.front || card.back != entry.back || !stays
                        card.front = entry.front
                        card.back = entry.back
                        card.position = position
                        if !stays { card.subject = matches.first }
                        if changed { summary.updated += 1 } else { summary.unchanged += 1 }
                    } else {
                        context.insert(Card(
                            cardID: entry.id, front: entry.front, back: entry.back,
                            position: position, subject: matches.first
                        ))
                        summary.added += 1
                    }
                    position += 1
                }
            }
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        return summary
    }

    /// Saves each answer at once, so leaving mid-session keeps it. Reminders and widget are untouched.
    func answer(_ card: Card, grade: SM2.Grade, now: Date, calendar: Calendar) throws {
        card.review = SM2.answer(card.review, grade: grade, now: now, calendar: calendar)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    private static func sameName(_ first: String, _ second: String) -> Bool {
        first.trimmingCharacters(in: .whitespacesAndNewlines)
            .compare(second, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
    }
}
