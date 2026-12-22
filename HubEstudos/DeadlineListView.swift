import SwiftData
import SwiftUI
import UIKit

struct DeadlineListView: View {
    @Environment(Library.self) private var library
    let deadlines: [Deadline]
    let now: Date
    let edit: (DeadlineEditor) -> Void
    @State private var showsDone: Bool

    init(
        deadlines: [Deadline], now: Date, showsDone: Bool = false, edit: @escaping (DeadlineEditor) -> Void
    ) {
        self.deadlines = deadlines
        self.now = now
        self.edit = edit
        _showsDone = State(initialValue: showsDone)
    }

    var body: some View {
        let (overdue, upcoming) = Planner.split(deadlines, now: now)
        let done = Planner.done(deadlines)
        if overdue.isEmpty && upcoming.isEmpty && done.isEmpty {
            ContentUnavailableView {
                Label("Nenhum prazo", systemImage: "clock")
            } description: {
                Text("Cadastre sua primeira entrega.")
            } actions: {
                Button("Nova entrega") { edit(DeadlineEditor(deadline: nil)) }
                    .buttonStyle(.borderedProminent)
                    .foregroundStyle(Style.onAccent)
            }
        } else {
            List {
                if library.access == .denied {
                    row { NoPermissionBanner() }
                }
                if overdue.isEmpty && upcoming.isEmpty {
                    row {
                        ContentUnavailableView(
                            "Nenhum prazo aberto", systemImage: "clock", description: Text("Tudo entregue.")
                        )
                    }
                }
                if let next = upcoming.first {
                    item(next) { NextDeadlineCard(deadline: next, now: now) }
                }
                ForEach(overdue) { deadline in
                    item(deadline) { OverdueStrip(deadline: deadline, now: now) }
                }
                if upcoming.count > 1 {
                    row { Text("Depois").font(.title3.bold()).accessibilityAddTraits(.isHeader) }
                    ForEach(upcoming.dropFirst()) { deadline in
                        item(deadline) { DeadlineRow(deadline: deadline, showsDate: true) }
                    }
                }
                if !done.isEmpty {
                    row { doneHeader(count: done.count) }
                    if showsDone {
                        ForEach(done) { doneItem($0) }
                    }
                }
            }
            .onChange(of: done.isEmpty) { _, empty in
                if empty { showsDone = false }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
    }

    private func doneHeader(count: Int) -> some View {
        Button {
            withAnimation { showsDone.toggle() }
        } label: {
            Label("Concluídas (\(count))", systemImage: showsDone ? "chevron.down" : "chevron.right")
                .font(.headline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(showsDone ? "Aberta" : "Recolhida")
        .accessibilityIdentifier("done-header")
    }

    private func doneItem(_ deadline: Deadline) -> some View {
        row { DeadlineRow(deadline: deadline, showsDate: true) }
            .contentShape(Rectangle())
            .onTapGesture { edit(DeadlineEditor(deadline: deadline)) }
            .deadlineActions(deadline, library: library, edit: edit)
    }

    private func row(@ViewBuilder content: () -> some View) -> some View {
        content()
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
    }

    private func item(_ deadline: Deadline, @ViewBuilder content: () -> some View) -> some View {
        row(content: content)
            .contentShape(Rectangle())
            .onTapGesture { edit(DeadlineEditor(deadline: deadline)) }
            .deadlineActions(deadline, library: library, edit: edit)
    }
}

extension View {
    /// Swipe and long press offer the same three actions everywhere a deadline appears.
    func deadlineActions(
        _ deadline: Deadline, library: Library, edit: @escaping (DeadlineEditor) -> Void
    ) -> some View {
        let title = deadline.isDone ? "Reabrir" : "Concluir"
        let symbol = deadline.isDone ? "arrow.uturn.backward" : "checkmark"
        let toggle = { deadline.isDone ? library.reopen(deadline) : library.complete(deadline) }
        return swipeActions(edge: .leading) {
            Button(title, systemImage: symbol, action: toggle).tint(.green)
        }
        .swipeActions(edge: .trailing) {
            Button("Excluir", systemImage: "trash", role: .destructive) { library.delete(deadline) }
        }
        .contextMenu {
            Button(title, systemImage: symbol, action: toggle)
            Button("Editar", systemImage: "pencil") { edit(DeadlineEditor(deadline: deadline)) }
            Button("Excluir", systemImage: "trash", role: .destructive) { library.delete(deadline) }
        }
    }
}

#Preview("Cheia") {
    PreviewData.list(filled: true)
}

#Preview("Concluídas abertas") {
    PreviewData.list(filled: true, done: 2, showsDone: true)
}

#Preview("Só concluídas, escuro") {
    PreviewData.list(filled: true, done: 4)
        .preferredColorScheme(.dark)
}

#Preview("Vazia") {
    PreviewData.list(filled: false)
}
