import SwiftData
import SwiftUI

struct StudyView: View {
    @Environment(Library.self) private var library
    @Environment(\.dismiss) private var dismiss
    let subject: Subject
    /// Taken once when the session opens: repeated cards stay here after they stop being due.
    @State private var queue: [Card] = []
    @State private var total: Int?
    @State private var revealed: Bool
    @State private var failure: String?

    init(subject: Subject, revealed: Bool = false) {
        self.subject = subject
        _revealed = State(initialValue: revealed)
    }

    var body: some View {
        NavigationStack {
            Group {
                if let card = queue.first, let total {
                    VStack(spacing: 16) {
                        Text("\(total - queue.count + 1) de \(total) · restam \(queue.count)")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        FlashcardView(front: card.front, back: revealed ? card.back : nil)
                        Spacer(minLength: 0)
                        if revealed {
                            GradeBar { answer(card, $0) }
                        } else {
                            PrimaryButton(title: "Mostrar resposta") { revealed = true }
                        }
                    }
                    .padding()
                    .navigationTitle(subject.name)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Fechar", systemImage: "xmark") { dismiss() }
                        }
                    }
                } else if let total {
                    SessionDoneView(
                        subject: subject.name, reviewed: total,
                        next: SM2.nextReview(of: subject.cards.map(\.review), after: .now)
                    ) { dismiss() }
                }
            }
            .background(Style.background)
        }
        .onAppear(perform: start)
        .alert("Erro", isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })) {
            Button("OK") { failure = nil }
        } message: {
            Text(failure ?? "")
        }
    }

    private func start() {
        guard total == nil else { return }
        queue = SM2.queue(subject.cards, state: \.review, position: \.position, now: .now)
        total = queue.count
    }

    private func answer(_ card: Card, _ grade: SM2.Grade) {
        do {
            try library.answer(card, grade: grade, now: .now, calendar: Style.calendar)
            queue = SM2.advance(queue, grade: grade)
            revealed = false
        } catch {
            failure = "Não foi possível salvar. Tente de novo."
        }
    }
}

struct FlashcardView: View {
    let front: String
    /// `nil` while the answer is hidden.
    let back: String?

    var body: some View {
        GeometryReader { space in
            ScrollView {
                VStack(spacing: 16) {
                    Text(front).font(.title3.weight(.semibold))
                    if let back {
                        Divider()
                        Text(back).font(.title3)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: space.size.height)
            }
        }
        .frame(maxHeight: 440)
        .background(Style.card, in: RoundedRectangle(cornerRadius: 22))
    }
}

struct GradeBar: View {
    let answer: (SM2.Grade) -> Void

    var body: some View {
        // Two rows when large text does not fit in one.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) { ForEach(SM2.Grade.allCases, id: \.self) { button($0) } }
            VStack(spacing: 8) {
                HStack(spacing: 8) { button(.again); button(.hard) }
                HStack(spacing: 8) { button(.good); button(.easy) }
            }
        }
    }

    private func button(_ grade: SM2.Grade) -> some View {
        Button { answer(grade) } label: {
            Text(grade.title).lineLimit(1).fixedSize().frame(maxWidth: .infinity, minHeight: 32)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(.primary)
    }
}

extension SM2.Grade {
    var title: String {
        switch self {
        case .again: "Errei"
        case .hard: "Difícil"
        case .good: "Bom"
        case .easy: "Fácil"
        }
    }
}

struct PrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).frame(maxWidth: .infinity, minHeight: 32).foregroundStyle(Style.onAccent)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
    }
}

struct SessionDoneView: View {
    let subject: String
    let reviewed: Int
    let next: Date?
    let finish: () -> Void

    var body: some View {
        VStack {
            ContentUnavailableView {
                Label {
                    Text("Sessão concluída")
                } icon: {
                    Image(systemName: "checkmark").foregroundStyle(Style.accent)
                }
            } description: {
                Text(message)
            }
            PrimaryButton(title: "Concluir", action: finish).padding()
        }
    }

    private var message: String {
        let count = reviewed == 1 ? "1 cartão de \(subject) revisado." : "\(reviewed) cartões de \(subject) revisados."
        guard let next else { return count }
        return "\(count) Próxima revisão: \(Planner.when(next, from: .now, calendar: Style.calendar))."
    }
}

private struct StudyPreview: View {
    var revealed = false
    @Query(sort: \Subject.name) private var subjects: [Subject]

    var body: some View {
        if let subject = subjects.last { StudyView(subject: subject, revealed: revealed) }
    }
}

#Preview("Frente") {
    PreviewData.host(filled: false, cards: .due) { StudyPreview() }
}

#Preview("Verso, escuro") {
    PreviewData.host(filled: false, cards: .due) { StudyPreview(revealed: true) }
        .preferredColorScheme(.dark)
}

#Preview("Cartão: frente") {
    FlashcardView(front: PreviewData.card.front, back: nil).padding().background(Style.background)
}

#Preview("Cartão: verso, escuro") {
    FlashcardView(front: PreviewData.card.front, back: PreviewData.card.back)
        .padding()
        .background(Style.background)
        .preferredColorScheme(.dark)
}

#Preview("Notas") {
    GradeBar { _ in }.padding()
}

#Preview("Notas, texto grande, escuro") {
    GradeBar { _ in }.padding().dynamicTypeSize(.accessibility3).preferredColorScheme(.dark)
}

#Preview("Botão principal") {
    PrimaryButton(title: "Mostrar resposta") {}.padding().tint(Style.accent)
}

#Preview("Sessão concluída") {
    SessionDoneView(subject: "Redes", reviewed: 5, next: .now.addingTimeInterval(86_400)) {}.tint(Style.accent)
}

#Preview("Sessão concluída, escuro") {
    SessionDoneView(subject: "Redes", reviewed: 1, next: nil) {}.tint(Style.accent).preferredColorScheme(.dark)
}
