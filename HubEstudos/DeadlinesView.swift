import SwiftData
import SwiftUI
import UIKit

enum DeadlineMode: String, CaseIterable {
    case list = "Lista"
    case calendar = "Calendário"
}

struct DeadlineEditor: Identifiable {
    let id = UUID()
    let deadline: Deadline?
}

struct DeadlinesView: View {
    @Environment(Library.self) private var library
    @Environment(\.scenePhase) private var scenePhase
    @Query private var deadlines: [Deadline]
    @State private var mode: DeadlineMode
    @State private var editor: DeadlineEditor?

    init(mode: DeadlineMode = .list) {
        _mode = State(initialValue: mode)
    }

    var body: some View {
        @Bindable var library = library
        NavigationStack {
            VStack(spacing: 8) {
                Picker("Visualização", selection: $mode) {
                    ForEach(DeadlineMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                TimelineView(.everyMinute) { timeline in
                    switch mode {
                    case .list:
                        DeadlineListView(deadlines: deadlines, now: timeline.date) { editor = $0 }
                    case .calendar:
                        CalendarView(deadlines: deadlines, now: timeline.date) { editor = $0 }
                    }
                }
            }
            .background(Style.background)
            .navigationTitle("Prazos")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink("Disciplinas") { SubjectsView() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Nova entrega", systemImage: "plus") { editor = DeadlineEditor(deadline: nil) }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("add-deadline")
                }
            }
            .sheet(item: $editor) { DeadlineFormView(deadline: $0.deadline) }
            .alert("Erro", isPresented: .constant(library.errorMessage != nil)) {
                Button("OK") { library.errorMessage = nil }
            } message: {
                Text(library.errorMessage ?? "")
            }
        }
        .onChange(of: scenePhase, initial: true) { _, phase in
            guard phase == .active else { return }
            library.adoptWidgetCompletions()
            library.sync()
        }
    }
}

#Preview("Lista") {
    PreviewData.host(filled: true) { DeadlinesView() }
        .frame(height: 800)
}

#Preview("Calendário, escuro") {
    PreviewData.host(filled: true) { DeadlinesView(mode: .calendar) }
        .preferredColorScheme(.dark)
}

#Preview("Vazio") {
    PreviewData.host(filled: false) { DeadlinesView() }
}

#Preview("Sem permissão de aviso") {
    PreviewData.host(filled: true, access: .denied) { DeadlinesView() }
}
