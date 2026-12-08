import SwiftData
import SwiftUI

struct DeadlineFormView: View {
    @Environment(Library.self) private var library
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Subject.name) private var subjects: [Subject]

    private let deadline: Deadline?
    @State private var title: String
    @State private var subject: Subject?
    @State private var due: Date
    @State private var showsErrors: Bool

    init(deadline: Deadline?, showsErrors: Bool = false) {
        self.deadline = deadline
        _title = State(initialValue: deadline?.title ?? "")
        _subject = State(initialValue: deadline?.subject)
        _due = State(initialValue: deadline?.due ?? Self.defaultDue())
        _showsErrors = State(initialValue: showsErrors)
    }

    /// One week ahead at 19:00, so both reminders still fit.
    private static func defaultDue() -> Date {
        let week = Style.calendar.date(byAdding: .day, value: 7, to: .now) ?? .now
        return Style.calendar.date(bySettingHour: 19, minute: 0, second: 0, of: week) ?? week
    }

    private var missingTitle: Bool { title.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Título", text: $title)
                        .accessibilityIdentifier("deadline-title")
                } footer: {
                    if showsErrors && missingTitle { FieldError("Informe o título.") }
                }
                Section {
                    Picker("Disciplina", selection: $subject) {
                        Text("Escolher").tag(Subject?.none)
                        ForEach(subjects) { Text($0.name).tag(Subject?.some($0)) }
                    }
                    .accessibilityIdentifier("deadline-subject")
                    NavigationLink("Gerenciar disciplinas") { SubjectsView() }
                } footer: {
                    if showsErrors && subject == nil { FieldError("Escolha uma disciplina.") }
                }
                Section {
                    DatePicker("Data", selection: $due, displayedComponents: .date)
                    DatePicker("Hora", selection: $due, displayedComponents: .hourAndMinute)
                } footer: {
                    Text("Avisos 48h e 24h antes.")
                }
                if let deadline {
                    Button("Excluir entrega", role: .destructive) {
                        dismiss()
                        library.delete(deadline)
                    }
                }
            }
            .navigationTitle(deadline == nil ? "Nova entrega" : "Editar entrega")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar", systemImage: "checkmark") {
                        if library.save(deadline, title: title, due: due, subject: subject) {
                            dismiss()
                        } else {
                            showsErrors = true
                        }
                    }
                    .accessibilityIdentifier("save-deadline")
                }
            }
        }
    }
}

struct FieldError: View {
    let message: String

    init(_ message: String) {
        self.message = message
    }

    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle").foregroundStyle(Style.danger)
    }
}

#Preview("Nova") {
    PreviewData.host(filled: true) { DeadlineFormView(deadline: nil) }
}

#Preview("Com erros") {
    PreviewData.host(filled: true) { DeadlineFormView(deadline: nil, showsErrors: true) }
}

#Preview("Mensagem de erro") {
    FieldError("Informe o título.").padding()
}
