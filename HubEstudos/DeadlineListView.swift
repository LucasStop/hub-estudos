import SwiftData
import SwiftUI
import UIKit

struct DeadlineListView: View {
    @Environment(Library.self) private var library
    let deadlines: [Deadline]
    let now: Date
    let edit: (DeadlineEditor) -> Void

    var body: some View {
        let (overdue, upcoming) = Planner.split(deadlines, now: now)
        if overdue.isEmpty && upcoming.isEmpty {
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
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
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
        swipeActions(edge: .leading) {
            Button("Concluir", systemImage: "checkmark") { library.complete(deadline) }.tint(.green)
        }
        .swipeActions(edge: .trailing) {
            Button("Excluir", systemImage: "trash", role: .destructive) { library.delete(deadline) }
        }
        .contextMenu {
            Button("Concluir", systemImage: "checkmark") { library.complete(deadline) }
            Button("Editar", systemImage: "pencil") { edit(DeadlineEditor(deadline: deadline)) }
            Button("Excluir", systemImage: "trash", role: .destructive) { library.delete(deadline) }
        }
    }
}

#Preview("Cheia") {
    PreviewData.list(filled: true)
}

#Preview("Vazia") {
    PreviewData.list(filled: false)
}
