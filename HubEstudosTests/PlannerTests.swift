import Foundation
@testable import HubEstudos
import Testing

private struct Item: Dated {
    var due: Date
    var isDone = false
}

private let calendar: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "America/Sao_Paulo") ?? .gmt
    return calendar
}()

private func date(_ month: Int, _ day: Int, _ hour: Int = 12, _ minute: Int = 0) -> Date {
    let components = DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute)
    return calendar.date(from: components) ?? .distantPast
}

struct PlannerTests {
    private struct Entry: Dated {
        let due: Date
        let isDone: Bool
    }

    @Test func doneListsOnlyFinishedItemsLatestDueFirst() {
        let items = [(1, true), (3, true), (2, false)].map {
            Entry(due: Date(timeIntervalSince1970: Double($0.0)), isDone: $0.1)
        }
        #expect(Planner.done(items).map(\.due.timeIntervalSince1970) == [3, 1])
        #expect(Planner.done([Entry]()).isEmpty)
    }

    @Test func splitsOpenItemsIntoOverdueAndUpcomingInDateOrder() {
        let now = date(12, 8)
        let items = [Item(due: date(12, 20)), Item(due: date(12, 7)), Item(due: date(12, 9)),
                     Item(due: date(12, 1), isDone: true)]
        let result = Planner.split(items, now: now)
        #expect(result.overdue.map(\.due) == [date(12, 7)])
        #expect(result.upcoming.map(\.due) == [date(12, 9), date(12, 20)])
    }

    @Test func countsCalendarDaysAcrossMidnight() {
        #expect(Planner.days(from: date(12, 8, 23, 59), to: date(12, 9, 0, 1), calendar: calendar) == 1)
        #expect(Planner.days(from: date(12, 8, 0, 1), to: date(12, 8, 23, 59), calendar: calendar) == 0)
        #expect(Planner.relative(days: -1) == "Ontem")
        #expect(Planner.relative(days: 2) == "Em 2 dias")
    }

    @Test func groupsByLocalDayAtTheTurnOfTheMonth() {
        let items = [Item(due: date(11, 30, 23, 30)), Item(due: date(12, 1, 0, 30))]
        let grouped = Planner.byDay(items, calendar: calendar)
        #expect(grouped[date(11, 30, 0)]?.count == 1)
        #expect(grouped[date(12, 1, 0)]?.count == 1)
    }

    @Test func capitalizesOnlyTheFirstLetterOfDates() {
        #expect(Style.sentence("dezembro de 2026") == "Dezembro de 2026")
    }

    /// Regression: with one deadline the button said "entregas".
    @Test func deletionCopyAgreesWithTheTotal() {
        #expect(Planner.deletionCopy(deadlines: 1).button == "Excluir disciplina e entrega")
        #expect(Planner.deletionCopy(deadlines: 3).button == "Excluir disciplina e 3 entregas")
        #expect(Planner.deletionCopy(deadlines: 3).message == "3 entregas também serão excluídas.")
    }

    @Test func monthGridPadsWholeWeeks() {
        // 1 December 2026 is a Tuesday: two blanks before it with Sunday first.
        let grid = Planner.monthGrid(containing: date(12, 8), calendar: calendar)
        #expect(grid.count == 35)
        #expect(grid.prefix(2).allSatisfy { $0 == nil })
        #expect(grid[2] == date(12, 1, 0))
        #expect(grid.compactMap { $0 }.count == 31)
    }

    @Test func widgetRefreshesAtDueTimesAndAtMidnight() {
        let now = date(12, 8, 10)
        let dates = Planner.refreshDates(now: now, dues: [date(12, 8, 19), date(12, 10)], calendar: calendar)
        #expect(dates == [now, date(12, 8, 19).addingTimeInterval(1), date(12, 9, 0)])
    }
}

struct ReminderPlanTests {
    private func source(due: Date) -> ReminderSource {
        ReminderSource(id: UUID(), title: "Lista", subject: "Redes", due: due)
    }

    @Test func schedules48And24HoursBefore() {
        let plan = ReminderPlan.make([source(due: date(12, 20, 19))], now: date(12, 8))
        #expect(plan.map(\.fireDate) == [date(12, 18, 19), date(12, 19, 19)])
    }

    @Test func skipsMomentsAlreadyPast() {
        let now = date(12, 8)
        #expect(ReminderPlan.make([source(due: date(12, 9, 18))], now: now).count == 1)
        #expect(ReminderPlan.make([source(due: date(12, 8, 20))], now: now).isEmpty)
    }

    @Test func keepsOnlyTheNearest64() {
        let sources = (10..<50).map { source(due: date(12, 1).addingTimeInterval(Double($0) * 86_400)) }
        let plan = ReminderPlan.make(sources.reversed(), now: date(12, 1))
        #expect(plan.count == 64)
        #expect(plan.first?.fireDate == date(12, 9))
    }

    @Test func deletionCopyCountsTheCards() {
        #expect(Planner.deletionCopy(deadlines: 0, cards: 18).button == "Excluir disciplina e 18 cartões")
        #expect(Planner.deletionCopy(deadlines: 0, cards: 1).message
            == "1 cartão também será excluído, com o progresso de estudo.")
        let both = Planner.deletionCopy(deadlines: 1, cards: 1)
        #expect(both.button == "Excluir disciplina e tudo")
        #expect(both.message == "1 entrega e 1 cartão também serão excluídos, com o progresso de estudo.")
    }
}
