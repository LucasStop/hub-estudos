import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct ImportReport: Identifiable {
    let id = UUID()
    let file: String
    let summary: ImportSummary
}

struct CardsView: View {
    @Environment(Library.self) private var library
    @Query(sort: \Subject.name) private var subjects: [Subject]
    @Query private var cards: [Card]
    @State private var picking = false
    @State private var report: ImportReport?
    @State private var studying: Subject?
    @State private var failure: String?

    init(failure: String? = nil) {
        _failure = State(initialValue: failure)
    }

    var body: some View {
        NavigationStack {
            TimelineView(.everyMinute) { timeline in
                if cards.isEmpty {
                    NoCardsView(importFile: importTapped)
                } else {
                    DeckList(subjects: subjects, cards: cards, now: timeline.date) { studying = $0 }
                }
            }
            .background(Style.background)
            .navigationTitle("Cartões")
            .toolbar {
                if !cards.isEmpty {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Importar", action: importTapped)
                    }
                }
            }
        }
        .fileImporter(isPresented: $picking, allowedContentTypes: [.json]) { result in
            switch result {
            case .success(let url): load(url)
            case .failure: failure = DeckFile.Failure.unreadable.localizedDescription
            }
        }
        .sheet(item: $report) { ImportResultView(report: $0) }
        .fullScreenCover(item: $studying) { StudyView(subject: $0) }
        .alert(
            "Não foi possível importar",
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })
        ) {
            Button("OK") { failure = nil }
        } message: {
            Text("\(failure ?? "") Nada foi alterado.")
        }
    }

    private func importTapped() {
        #if DEBUG
        // UI tests cannot drive the system file picker: the fixture takes its place.
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-memoryStore"), let flag = arguments.firstIndex(of: "-importFile"),
           arguments.indices.contains(flag + 1) {
            load(URL(fileURLWithPath: arguments[flag + 1]))
            return
        }
        #endif
        picking = true
    }

    private func load(_ url: URL) {
        do {
            let summary = try library.apply(DeckFile(contentsOf: url))
            report = ImportReport(file: url.lastPathComponent, summary: summary)
        } catch let error as DeckFile.Failure {
            failure = error.localizedDescription
        } catch {
            failure = "Não foi possível salvar. Tente de novo."
        }
    }
}

struct NoCardsView: View {
    let importFile: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("Nenhum cartão", systemImage: "rectangle.stack")
        } description: {
            Text("Importe um arquivo JSON para começar a estudar.")
        } actions: {
            Button("Importar arquivo", action: importFile)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .foregroundStyle(Style.onAccent)
        }
    }
}

struct DeckList: View {
    let subjects: [Subject]
    let cards: [Card]
    let now: Date
    let study: (Subject) -> Void

    var body: some View {
        let bySubject = Dictionary(grouping: cards) { $0.subject?.persistentModelID }
        let due = cards.filter { $0.review.isDue(now: now) }.count
        List {
            Section {
                ForEach(subjects) { subject in
                    if let deck = bySubject[subject.persistentModelID] {
                        let today = deck.filter { $0.review.isDue(now: now) }.count
                        if today > 0 {
                            Button { study(subject) } label: {
                                DeckRow(name: subject.name, total: deck.count, due: today)
                            }
                            .foregroundStyle(.primary)
                        } else {
                            DeckRow(name: subject.name, total: deck.count, due: 0)
                        }
                    }
                }
            } header: {
                if due == 0, let next = SM2.nextReview(of: cards.map(\.review), after: now) {
                    Text("Nada para hoje. Próxima revisão: \(Planner.when(next, from: now, calendar: Style.calendar)).")
                        .font(.footnote)
                        .textCase(nil)
                }
            }
        }
    }
}

struct DeckRow: View {
    let name: String
    let total: Int
    let due: Int

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                Text(total == 1 ? "1 cartão" : "\(total) cartões").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(due == 0 ? "Em dia" : "\(due) para hoje").foregroundStyle(.secondary)
            if due > 0 {
                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview("Baralhos") {
    PreviewData.host(filled: false, cards: .due) { CardsView() }
}

#Preview("Nada para hoje, escuro") {
    PreviewData.host(filled: false, cards: .nothingDue) { CardsView() }
        .preferredColorScheme(.dark)
}

#Preview("Vazio") {
    PreviewData.host(filled: false) { CardsView() }
}

#Preview("Erro de arquivo") {
    PreviewData.host(filled: false, cards: .due) { CardsView(failure: "ID repetido: redes-osi-003.") }
}

#Preview("Componente: sem cartões, escuro") {
    NoCardsView {}.preferredColorScheme(.dark).tint(Style.accent)
}

private struct DeckListPreview: View {
    @Query(sort: \Subject.name) private var subjects: [Subject]
    @Query private var cards: [Card]

    var body: some View {
        DeckList(subjects: subjects, cards: cards, now: .now) { _ in }
    }
}

#Preview("Componente: lista") {
    PreviewData.host(filled: false, cards: .due) { DeckListPreview() }
}

#Preview("Componente: lista, nada para hoje, escuro") {
    PreviewData.host(filled: false, cards: .nothingDue) { DeckListPreview() }
        .preferredColorScheme(.dark)
}

#Preview("Linha: para hoje") {
    List { DeckRow(name: "Redes", total: 18, due: 5) }
}

#Preview("Linha: em dia, escuro") {
    List { DeckRow(name: "Metodologia", total: 1, due: 0) }.preferredColorScheme(.dark)
}
