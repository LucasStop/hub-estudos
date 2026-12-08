import SwiftData
import SwiftUI

/// In-memory sample data for `#Preview` and for screenshots (`-sampleData`).
@MainActor
enum PreviewData {
    static func host(
        filled: Bool, access: NotificationAccess = .granted, @ViewBuilder content: () -> some View
    ) -> some View {
        let (library, _) = make(filled: filled, access: access)
        return content()
            .environment(library)
            .modelContainer(library.container)
            .environment(\.locale, Style.locale)
            .tint(Style.accent)
    }

    static func list(filled: Bool) -> some View {
        let (library, items) = make(filled: filled)
        return DeadlineListView(deadlines: items, now: .now) { _ in }.environment(library)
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
