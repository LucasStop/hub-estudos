import SwiftData
import SwiftUI

struct SubjectsView: View {
    @Environment(Library.self) private var library
    @Query(sort: \Subject.name) private var subjects: [Subject]
    @State private var name = ""
    @State private var pendingDelete: Subject?
    /// Name of the subject whose deletion dialog opens at once, for previews.
    var confirming: String?

    var body: some View {
        Form {
            if !subjects.isEmpty {
                Section {
                    ForEach(subjects) { subject in
                        SubjectRow(subject: subject)
                            .swipeActions {
                                Button("Excluir", systemImage: "trash") { remove(subject) }.tint(.red)
                            }
                    }
                }
            }
            Section {
                TextField("Nome da nova disciplina", text: $name)
                    .onSubmit(add)
                    .accessibilityIdentifier("subject-name")
                Button("Adicionar", action: add)
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
            } header: {
                if subjects.isEmpty {
                    Text("Nenhuma disciplina. Adicione uma para cadastrar entregas.").textCase(nil)
                }
            }
        }
        .navigationTitle("Disciplinas")
        .onAppear { pendingDelete = subjects.first { $0.name == confirming } }
        .confirmationDialog(
            "Excluir \"\(pendingDelete?.name ?? "")\"?",
            isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
            titleVisibility: .visible,
            presenting: pendingDelete
        ) { subject in
            Button(copy(for: subject).button, role: .destructive) {
                library.delete(subject)
            }
        } message: { subject in
            Text(copy(for: subject).message)
        }
    }

    private func copy(for subject: Subject) -> (button: String, message: String) {
        Planner.deletionCopy(deadlines: subject.deadlines.count, cards: subject.cards.count)
    }

    private func add() {
        if library.addSubject(named: name) != nil { name = "" }
    }

    private func remove(_ subject: Subject) {
        if subject.deadlines.isEmpty && subject.cards.isEmpty {
            library.delete(subject)
        } else {
            pendingDelete = subject
        }
    }
}

struct SubjectRow: View {
    let subject: Subject

    var body: some View {
        HStack {
            Circle().fill(Style.subjectColor(subject.colorIndex)).frame(width: 10, height: 10)
                .accessibilityHidden(true)
            Text(subject.name)
            Spacer()
            Text("\(subject.deadlines.count) entrega\(subject.deadlines.count == 1 ? "" : "s")")
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Com disciplinas") {
    PreviewData.host(filled: true) { NavigationStack { SubjectsView() } }
}

#Preview("Excluir: entregas e cartões") {
    PreviewData.host(filled: true, cards: .due) { NavigationStack { SubjectsView(confirming: "Redes") } }
}

#Preview("Excluir: só cartões, escuro") {
    PreviewData.host(filled: false, cards: .due) { NavigationStack { SubjectsView(confirming: "Redes") } }
        .preferredColorScheme(.dark)
}

#Preview("Vazio") {
    PreviewData.host(filled: false) { NavigationStack { SubjectsView() } }
}

#Preview("Linha") {
    PreviewData.component { deadline in
        if let subject = deadline.subject { SubjectRow(subject: subject) }
    }
}
