import SwiftData
import SwiftUI

struct CalendarView: View {
    @Environment(Library.self) private var library
    let deadlines: [Deadline]
    let now: Date
    let edit: (DeadlineEditor) -> Void

    @State private var month = Date.now
    @State private var selected = Style.calendar.startOfDay(for: .now)

    var body: some View {
        let grouped = Planner.byDay(deadlines, calendar: Style.calendar)
        let items = grouped[selected] ?? []
        List {
            Section {
                MonthGrid(month: $month, selected: $selected, grouped: grouped, now: now)
                    .listRowInsets(EdgeInsets(top: 12, leading: 4, bottom: 8, trailing: 4))
            }
            Section {
                if items.isEmpty {
                    Text("Nenhuma entrega neste dia.").foregroundStyle(.secondary)
                }
                ForEach(items) { deadline in
                    DeadlineRow(deadline: deadline)
                        .contentShape(Rectangle())
                        .onTapGesture { edit(DeadlineEditor(deadline: deadline)) }
                        .deadlineActions(deadline, library: library, edit: edit)
                }
            } header: {
                Text(Style.sentence(Style.format(selected, .dateTime.weekday(.wide).day().month(.wide))))
            }
        }
    }
}

struct MonthGrid: View {
    @Binding var month: Date
    @Binding var selected: Date
    let grouped: [Date: [Deadline]]
    let now: Date

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: 6) {
            HStack {
                arrow("chevron.left", "Mês anterior", -1)
                Spacer()
                Text(Style.sentence(Style.format(month, .dateTime.month(.wide).year())))
                    .font(.headline)
                Spacer()
                arrow("chevron.right", "Próximo mês", 1)
            }
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(Array(["D", "S", "T", "Q", "Q", "S", "S"].enumerated()), id: \.offset) { _, letter in
                    Text(letter).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                ForEach(Array(Planner.monthGrid(containing: month, calendar: Style.calendar).enumerated()),
                        id: \.offset) { _, day in
                    if let day { cell(day) } else { Color.clear.frame(height: 44) }
                }
            }
        }
    }

    private func arrow(_ symbol: String, _ label: String, _ offset: Int) -> some View {
        Button {
            month = Style.calendar.date(byAdding: .month, value: offset, to: month) ?? month
        } label: {
            Image(systemName: symbol).frame(width: 44, height: 44)
        }
        .buttonStyle(.borderless)
        .accessibilityLabel(label)
    }

    private func cell(_ day: Date) -> some View {
        let items = grouped[day] ?? []
        let isSelected = day == selected
        let isToday = Style.calendar.isDate(day, inSameDayAs: now)
        let isLate = items.contains { $0.due < now }
        return Button {
            selected = day
        } label: {
            VStack(spacing: 2) {
                Text(Style.format(day, .dateTime.day()))
                    .font(.callout.weight(isSelected || isToday ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Style.onAccent : isLate ? Style.danger : .primary)
                    .frame(width: 34, height: 34)
                    .background(isSelected ? Style.accent : .clear, in: Circle())
                    .overlay(Circle().stroke(isToday && !isSelected ? Style.accent : .clear, lineWidth: 2))
                Circle()
                    .fill(items.first.map { Style.subjectColor($0.subject?.colorIndex) } ?? .clear)
                    .frame(width: 6, height: 6)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Style.format(day, .dateTime.day().month(.wide)))
        .accessibilityValue(items.isEmpty ? "" : "\(items.count) entrega\(items.count == 1 ? "" : "s")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview("Com entregas") {
    PreviewData.calendar(filled: true)
}

#Preview("Vazio, escuro") {
    PreviewData.calendar(filled: false).preferredColorScheme(.dark)
}

#Preview("Grade do mês") {
    @Previewable @State var month = Date.now
    @Previewable @State var selected = Style.calendar.startOfDay(for: .now)
    MonthGrid(month: $month, selected: $selected, grouped: [:], now: .now).padding()
}
