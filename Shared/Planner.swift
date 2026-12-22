import Foundation

/// Anything with a due date that can be finished.
protocol Dated {
    var due: Date { get }
    var isDone: Bool { get }
}

/// Pure rules of the deadlines tab: no SwiftUI, no storage, clock and calendar injected.
enum Planner {
    static let maxPendingReminders = 64

    static func open<Item: Dated>(_ items: [Item]) -> [Item] {
        items.filter { !$0.isDone }.sorted { $0.due < $1.due }
    }

    /// Finished items, latest due date first: the schema does not record when each was finished.
    static func done<Item: Dated>(_ items: [Item]) -> [Item] {
        items.filter(\.isDone).sorted { $0.due > $1.due }
    }

    static func split<Item: Dated>(_ items: [Item], now: Date) -> (overdue: [Item], upcoming: [Item]) {
        let sorted = open(items)
        return (sorted.filter { $0.due < now }, sorted.filter { $0.due >= now })
    }

    static func days(from now: Date, to due: Date, calendar: Calendar) -> Int {
        let start = calendar.startOfDay(for: now)
        let end = calendar.startOfDay(for: due)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    static func relative(days: Int) -> String {
        switch days {
        case 0: "Hoje"
        case 1: "Amanhã"
        case -1: "Ontem"
        case ..<0: "Há \(-days) dias"
        default: "Em \(days) dias"
        }
    }

    /// "amanhã" or "em 6 dias", for the middle of a sentence.
    static func when(_ date: Date, from now: Date, calendar: Calendar) -> String {
        relative(days: days(from: now, to: date, calendar: calendar)).lowercased()
    }

    /// Copy of the subject deletion dialog; the button and the message agree with the total.
    static func deletionCopy(deadlines count: Int, cards: Int = 0) -> (button: String, message: String) {
        if cards > 0 { return cardDeletionCopy(deadlines: count, cards: cards) }
        return count == 1
            ? ("Excluir disciplina e entrega", "1 entrega também será excluída.")
            : ("Excluir disciplina e \(count) entregas", "\(count) entregas também serão excluídas.")
    }

    private static func cardDeletionCopy(deadlines: Int, cards: Int) -> (button: String, message: String) {
        let cardText = cards == 1 ? "1 cartão" : "\(cards) cartões"
        let lost = "com o progresso de estudo."
        guard deadlines > 0 else {
            let verb = cards == 1 ? "será excluído" : "serão excluídos"
            return ("Excluir disciplina e \(cardText)", "\(cardText) também \(verb), \(lost)")
        }
        let deadlineText = deadlines == 1 ? "1 entrega" : "\(deadlines) entregas"
        return ("Excluir disciplina e tudo", "\(deadlineText) e \(cardText) também serão excluídos, \(lost)")
    }

    static func byDay<Item: Dated>(_ items: [Item], calendar: Calendar) -> [Date: [Item]] {
        Dictionary(grouping: open(items)) { calendar.startOfDay(for: $0.due) }
    }

    /// Days of the month, padded with `nil` so that every row has seven cells.
    static func monthGrid(containing date: Date, calendar: Calendar) -> [Date?] {
        guard let month = calendar.dateInterval(of: .month, for: date),
              let count = calendar.range(of: .day, in: .month, for: date)?.count
        else { return [] }
        let leading = (calendar.component(.weekday, from: month.start) - calendar.firstWeekday + 7) % 7
        let days = (0..<count).map { calendar.date(byAdding: .day, value: $0, to: month.start) }
        let trailing = (7 - (leading + count) % 7) % 7
        return Array(repeating: nil, count: leading) + days + Array(repeating: nil, count: trailing)
    }

    /// Moments when the widget text changes without any data change: due times and midnight.
    static func refreshDates(now: Date, dues: [Date], calendar: Calendar) -> [Date] {
        let today = calendar.startOfDay(for: now)
        let midnight = calendar.date(byAdding: .day, value: 1, to: today) ?? now.addingTimeInterval(86_400)
        let passing = dues.filter { $0 > now && $0 < midnight }.map { $0.addingTimeInterval(1) }
        return [now] + passing.sorted() + [midnight]
    }
}
