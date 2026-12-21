import Foundation

/// Original SM-2 (super-memory.org/english/ol/sm2.htm), with the ease factor in hundredths.
enum SM2 {
    static let minimumEase = 130

    enum Grade: Int, CaseIterable {
        case again = 2
        case hard = 3
        case good = 4
        case easy = 5

        /// Below "good" the card comes back in the same session.
        var repeats: Bool { rawValue < Grade.good.rawValue }
    }

    struct State: Equatable {
        var easeHundredths = 250
        var repetitions = 0
        var intervalDays = 0
        /// `nil` means never studied.
        var nextReview: Date?

        func isDue(now: Date) -> Bool {
            nextReview.map { $0 <= now } ?? true
        }
    }

    /// A card that is not due is returned unchanged, so only the first answer of the day counts.
    static func answer(_ state: State, grade: Grade, now: Date, calendar: Calendar) -> State {
        guard state.isDue(now: now) else { return state }
        var next = state
        if grade == .again {
            next.repetitions = 0
            next.intervalDays = 1
        } else {
            let missing = 5 - grade.rawValue
            next.easeHundredths = max(minimumEase, state.easeHundredths + 10 - missing * (8 + missing * 2))
            next.repetitions += 1
            next.intervalDays = switch next.repetitions {
            case 1: 1
            case 2: 6
            default: (state.intervalDays * next.easeHundredths + 99) / 100
            }
        }
        let today = calendar.startOfDay(for: now)
        next.nextReview = calendar.date(byAdding: .day, value: next.intervalDays, to: today)
        return next
    }

    /// Due cards from the oldest, then the new ones in file order.
    static func queue<Item>(
        _ items: [Item], state: (Item) -> State, position: (Item) -> Int, now: Date
    ) -> [Item] {
        items.filter { state($0).isDue(now: now) }.sorted { first, second in
            let dates = (state(first).nextReview ?? .distantFuture, state(second).nextReview ?? .distantFuture)
            return dates.0 == dates.1 ? position(first) < position(second) : dates.0 < dates.1
        }
    }

    /// Earliest day still ahead, or `nil` when no studied card is waiting.
    static func nextReview(of states: [State], after now: Date) -> Date? {
        states.compactMap(\.nextReview).filter { $0 > now }.min()
    }

    /// The queue after the current card was answered.
    static func advance<Item>(_ queue: [Item], grade: Grade) -> [Item] {
        guard let current = queue.first else { return [] }
        return Array(queue.dropFirst()) + (grade.repeats ? [current] : [])
    }
}

extension SchemaV2.Card {
    var review: SM2.State {
        get {
            SM2.State(
                easeHundredths: easeHundredths, repetitions: repetitions,
                intervalDays: intervalDays, nextReview: nextReview
            )
        }
        set {
            easeHundredths = newValue.easeHundredths
            repetitions = newValue.repetitions
            intervalDays = newValue.intervalDays
            nextReview = newValue.nextReview
        }
    }
}
