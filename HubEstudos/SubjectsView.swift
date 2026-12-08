import SwiftData
import SwiftUI

struct SubjectsView: View {
    @Environment(Library.self) private var library
    @Query(sort: \Subject.name) private var subjects: [Subject]
    @State private var name = ""
    @State private var pendingDelete: Subject?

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
        .confirmationDialog(
            "Excluir \"\(pendingDelete?.name ?? "")\"?",
            isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
            titleVisibility: .visible,
            presenting: pendingDelete
        ) { subject in
            Button("Excluir disciplina e entregas", role: .destructive) { library.delete(subject) }
        } message: { subject in
            let count = subject.deadlines.count
            Text(count == 1 ? "1 entrega também será excluída." : "\(count) entregas também serão excluídas.")
        }
    }

    private func add() {
        if library.addSubject(named: name) != nil { name = "" }
    }

    private func remove(_ subject: Subject) {
        if subject.deadlines.isEmpty {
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

#Preview("Vazio") {
    PreviewData.host(filled: false) { NavigationStack { SubjectsView() } }
}

#Preview("Linha") {
    PreviewData.component { deadline in
        if let subject = deadline.subject { SubjectRow(subject: subject) }
    }
}
