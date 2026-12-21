import Foundation
@testable import HubEstudos
import Testing

private struct Sample {
    let name: String
    let due: Date?
    let position: Int
}

struct SM2Tests {
    private static func calendar(_ zone: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: zone) ?? .gmt
        return calendar
    }

    private let calendar = Self.calendar("America/Sao_Paulo")

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) throws -> Date {
        let parts = DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)
        return try #require(calendar.date(from: parts))
    }

    @Test func followsTheReferenceSequence() throws {
        var state = SM2.State()
        var now = try date(1, 10)
        var intervals: [Int] = []
        var eases: [Int] = []
        for grade: SM2.Grade in [.good, .good, .good, .easy, .hard, .again] {
            state = SM2.answer(state, grade: grade, now: now, calendar: calendar)
            intervals.append(state.intervalDays)
            eases.append(state.easeHundredths)
            now = try #require(state.nextReview)
        }
        #expect(intervals == [1, 6, 15, 39, 96, 1])
        #expect(eases == [250, 250, 250, 260, 246, 246])
        #expect(state.repetitions == 0)
    }

    @Test func easeNeverDropsBelowTheMinimum() throws {
        var state = SM2.State()
        var now = try date(1, 10)
        for _ in 0..<12 {
            state = SM2.answer(state, grade: .hard, now: now, calendar: calendar)
            now = try #require(state.nextReview)
        }
        #expect(state.easeHundredths == 130)
    }

    @Test func countsCalendarDaysAroundMidnight() throws {
        let late = SM2.answer(SM2.State(), grade: .good, now: try date(10, 23, 59), calendar: calendar)
        let early = SM2.answer(SM2.State(), grade: .good, now: try date(11, 0, 1), calendar: calendar)
        #expect(late.nextReview == (try date(11, 0)))
        #expect(early.nextReview == (try date(12, 0)))
        #expect(!early.isDue(now: try date(11, 23, 59)))
        #expect(early.isDue(now: try date(12, 0)))
    }

    @Test func secondAnswerOfTheDayChangesNothing() throws {
        let first = SM2.answer(SM2.State(), grade: .again, now: try date(10, 9), calendar: calendar)
        let second = SM2.answer(first, grade: .easy, now: try date(10, 9, 5), calendar: calendar)
        #expect(second == first)
    }

    @Test func aNewTimeZoneKeepsTheStoredInstant() throws {
        let state = SM2.answer(SM2.State(), grade: .good, now: try date(10, 9), calendar: calendar)
        let tokyo = Self.calendar("Asia/Tokyo")
        let unchanged = SM2.answer(state, grade: .good, now: try date(10, 10), calendar: tokyo)
        #expect(unchanged.nextReview == (try date(11, 0)))
        let next = SM2.answer(state, grade: .good, now: try date(11, 0), calendar: tokyo)
        let start = tokyo.startOfDay(for: try date(11, 0))
        #expect(next.nextReview == tokyo.date(byAdding: .day, value: 6, to: start))
    }

    @Test func queuesDueByAgeThenNewByPositionAndRepeatsWeakAnswers() throws {
        let now = try date(10, 9)
        let cards = [
            Sample(name: "novo 2", due: nil, position: 2), Sample(name: "ontem", due: try date(9, 0), position: 3),
            Sample(name: "amanhã", due: try date(11, 0), position: 0), Sample(name: "novo 1", due: nil, position: 1),
            Sample(name: "antigo", due: try date(1, 0), position: 4)
        ]
        let queue = SM2.queue(cards, state: { SM2.State(nextReview: $0.due) }, position: \.position, now: now)
        #expect(queue.map(\.name) == ["antigo", "ontem", "novo 1", "novo 2"])
        #expect(SM2.advance(queue, grade: .hard).map(\.name) == ["ontem", "novo 1", "novo 2", "antigo"])
        #expect(SM2.advance(queue, grade: .good).count == 3)
    }
}
