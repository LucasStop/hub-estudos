import SwiftData
import SwiftUI

/// In-memory sample data for `#Preview` and for screenshots (`-sampleData`).
@MainActor
enum PreviewData {
    enum Cards {
        case none, due, nothingDue
    }

    /// Fictitious card for component previews; never inserted.
    static var card: Card {
        Card(
            cardID: "preview", front: "Quantas luas tem o planeta inventado Zorvan?", back: "Três.",
            position: 0, subject: nil
        )
    }

    static func host(
        filled: Bool, access: NotificationAccess = .granted, cards: Cards = .none,
        @ViewBuilder content: () -> some View
    ) -> some View {
        let (library, _) = make(filled: filled, access: access)
        if cards != .none { seedCards(library, due: cards == .due) }
        return content()
            .environment(library)
            .modelContainer(library.container)
            .environment(\.locale, Style.locale)
            .tint(Style.accent)
    }

    static func list(filled: Bool, done: Int = 0, showsDone: Bool = false) -> some View {
        let (library, items) = make(filled: filled)
        items.prefix(done).forEach(library.complete)
        return DeadlineListView(deadlines: items, now: .now, showsDone: showsDone) { _ in }.environment(library)
    }

    static func calendar(filled: Bool) -> some View {
        let (library, items) = make(filled: filled)
        return CalendarView(deadlines: items, now: .now) { _ in }.environment(library)
    }

    static func component(@ViewBuilder content: (Deadline) -> some View) -> some View {
        let (library, items) = make(filled: true)
        return VStack {
            if let first = items.first { content(first) }
        }
        .padding()
        .environment(library)
    }

    private static func make(filled: Bool, access: NotificationAccess = .granted) -> (Library, [Deadline]) {
        guard let container = try? Store.container(inMemory: true) else {
            preconditionFailure("In-memory store must open")
        }
        let library = Library(container: container, notifications: SilentNotifications(current: access))
        if filled { seed(library) }
        let items = (try? library.context.fetch(FetchDescriptor<Deadline>())) ?? []
        let (overdue, upcoming) = Planner.split(items, now: .now)
        return (library, upcoming + overdue)
    }

    /// Three fictitious decks; "Metodologia" never has cards for today.
    static func seedCards(_ library: Library, due: Bool) {
        let tomorrow = Date.now.addingTimeInterval(86_400)
        let existing = (try? library.context.fetch(FetchDescriptor<Subject>())) ?? []
        for (name, total, today) in [("Banco de Dados", 24, 8), ("Redes", 18, 5), ("Metodologia", 6, 0)] {
            guard let subject = existing.first(where: { $0.name == name }) ?? library.addSubject(named: name)
            else { continue }
            for index in 0..<total {
                let card = Card(
                    cardID: "\(name)-\(index)", front: "Pergunta fictícia \(index + 1) de \(name)?",
                    back: "Resposta fictícia \(index + 1).", position: index, subject: subject
                )
                if !due || index >= today { card.nextReview = tomorrow }
                library.context.insert(card)
            }
        }
        try? library.context.save()
    }

    static func seed(_ library: Library) {
        let database = library.addSubject(named: "Banco de Dados")
        let method = library.addSubject(named: "Metodologia")
        let networks = library.addSubject(named: "Redes")
        library.save(nil, title: "Lista 4", due: .now.addingTimeInterval(2 * 86_400), subject: database)
        library.save(nil, title: "Artigo, versão final", due: .now.addingTimeInterval(7 * 86_400), subject: method)
        library.save(nil, title: "Apresentação", due: .now.addingTimeInterval(10 * 86_400), subject: networks)
        library.save(nil, title: "Relatório de sprint", due: .now.addingTimeInterval(-86_400), subject: method)
    }
}
