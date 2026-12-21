import SwiftUI

struct ImportResultView: View {
    @Environment(\.dismiss) private var dismiss
    let report: ImportReport

    var body: some View {
        NavigationStack {
            List {
                Section {
                    row("Novos", report.summary.added)
                    row("Atualizados", report.summary.updated)
                    row("Inalterados", report.summary.unchanged)
                } header: {
                    Text(report.file).textCase(nil)
                } footer: {
                    Text("O progresso dos cartões já estudados foi mantido.")
                }
            }
            .navigationTitle("Importação concluída")
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Concluir") { dismiss() }.padding()
            }
        }
    }

    private func row(_ title: String, _ count: Int) -> some View {
        LabeledContent(title, value: "\(count)")
    }
}

#Preview("Resultado") {
    ImportResultView(report: ImportReport(
        file: "baralho-redes.json", summary: ImportSummary(added: 12, updated: 3, unchanged: 27)
    ))
    .tint(Style.accent)
}

#Preview("Nada mudou, escuro") {
    ImportResultView(report: ImportReport(file: "baralho-redes.json", summary: ImportSummary(unchanged: 42)))
        .tint(Style.accent)
        .preferredColorScheme(.dark)
}
