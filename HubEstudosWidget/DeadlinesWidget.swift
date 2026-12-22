import SwiftData
import SwiftUI
import WidgetKit

struct WidgetItem: Hashable {
    var id = UUID()
    let title: String
    let due: Date
}

struct Entry: TimelineEntry {
    let date: Date
    /// `nil` means the database could not be read.
    let items: [WidgetItem]?
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Entry {
        Entry(date: .now, items: [WidgetItem(title: "Entrega", due: .now)])
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (Entry) -> Void) {
        completion(Entry(date: .now, items: load()))
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<Entry>) -> Void) {
        let items = load()
        let dates = Planner.refreshDates(now: .now, dues: items?.map(\.due) ?? [], calendar: Style.calendar)
        completion(Timeline(entries: dates.map { Entry(date: $0, items: items) }, policy: .atEnd))
    }

    private func load() -> [WidgetItem]? {
        do {
            guard let container = try Store.containerForWidget() else { return nil }
            let context = ModelContext(container)
            let all = try context.fetch(FetchDescriptor<Deadline>(predicate: #Predicate { !$0.isDone }))
            return Planner.open(all).prefix(3).map { WidgetItem(id: $0.uuid, title: $0.title, due: $0.due) }
        } catch {
            return nil
        }
    }
}

struct DeadlinesWidgetView: View {
    let entry: Entry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Próximos prazos").font(.caption.bold()).foregroundStyle(Style.accent)
            if let items = entry.items {
                if items.isEmpty {
                    Text("Sem prazos abertos.").font(.subheadline).foregroundStyle(.secondary)
                }
                ForEach(items, id: \.self) { row($0) }
            } else {
                Text("Abra o app para carregar.").font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .containerBackground(Style.card, for: .widget)
    }

    private func row(_ item: WidgetItem) -> some View {
        let days = Planner.days(from: entry.date, to: item.due, calendar: Style.calendar)
        let late = item.due < entry.date
        return HStack(spacing: 4) {
            Button(intent: CompleteDeadlineIntent(id: item.id)) {
                Image(systemName: "circle")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .frame(width: 44, height: 36, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Concluir \(item.title)")
            Text(item.title).font(.subheadline).lineLimit(1)
            Spacer()
            if late {
                Label(
                    "Atrasada · \(Planner.relative(days: days).lowercased())",
                    systemImage: "exclamationmark.triangle"
                )
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Style.danger)
            } else {
                Text(when(item.due, days: days)).font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func when(_ due: Date, days: Int) -> String {
        switch days {
        case 0, 1: "\(Planner.relative(days: days).lowercased()), \(Style.time(due))"
        case 2...6: "\(Style.format(due, .dateTime.weekday(.abbreviated))), \(Style.time(due))"
        default: Style.format(due, .dateTime.day().month(.abbreviated))
        }
    }
}

@main
struct DeadlinesWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "deadlines", provider: Provider()) { entry in
            DeadlinesWidgetView(entry: entry)
        }
        .configurationDisplayName("Próximos prazos")
        .supportedFamilies([.systemMedium])
    }
}

#Preview("Estados", as: .systemMedium) {
    DeadlinesWidget()
} timeline: {
    Entry(date: .now, items: [
        WidgetItem(title: "Relatório de sprint", due: .now.addingTimeInterval(-86_400)),
        WidgetItem(title: "Lista 4", due: .now.addingTimeInterval(2 * 86_400)),
        WidgetItem(title: "Artigo, versão final", due: .now.addingTimeInterval(7 * 86_400))
    ])
    Entry(date: .now, items: [])
    Entry(date: .now, items: nil)
}
