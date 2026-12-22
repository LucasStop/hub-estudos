import SwiftData
import SwiftUI
import UIKit

struct NextDeadlineCard: View {
    let deadline: Deadline
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("PRÓXIMA ENTREGA").font(.caption.weight(.semibold))
            Text(Planner.relative(days: Planner.days(from: now, to: deadline.due, calendar: Style.calendar)))
                .font(.largeTitle.bold())
            Text(deadline.title).font(.headline)
            Text(detail).font(.subheadline)
        }
        .foregroundStyle(Style.onAccent)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Style.accent, in: RoundedRectangle(cornerRadius: 22))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var detail: String {
        let date = Style.format(deadline.due, .dateTime.weekday(.abbreviated).day().month(.abbreviated))
        return "\(deadline.subject?.name ?? "") · \(date), \(Style.time(deadline.due))"
    }
}

struct OverdueStrip: View {
    let deadline: Deadline
    let now: Date

    var body: some View {
        HStack(spacing: 8) {
            Label("Atrasada", systemImage: "exclamationmark.triangle")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Style.danger)
            Text(deadline.title).font(.subheadline).lineLimit(2)
            Spacer()
            Text(Planner.relative(days: Planner.days(from: now, to: deadline.due, calendar: Style.calendar)))
                .font(.caption)
                .foregroundStyle(Style.danger)
        }
        .padding(12)
        .background(Style.danger.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

struct DeadlineRow: View {
    @Environment(Library.self) private var library
    let deadline: Deadline
    var showsDate = false

    var body: some View {
        HStack(spacing: 12) {
            // One element for the text side: the row opens the editor when tapped.
            HStack(spacing: 12) {
                if showsDate {
                    VStack {
                        Text(Style.format(deadline.due, .dateTime.day())).font(.title3.bold())
                        Text(Style.format(deadline.due, .dateTime.month(.abbreviated)))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .frame(minWidth: 38)
                }
                RoundedRectangle(cornerRadius: 2)
                    .fill(Style.subjectColor(deadline.subject?.colorIndex))
                    .frame(width: 4, height: 40)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(deadline.title).font(.headline)
                        .strikethrough(deadline.isDone)
                        .foregroundStyle(deadline.isDone ? .secondary : .primary)
                    Text("\(deadline.subject?.name ?? "") · \(Style.time(deadline.due))")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(minHeight: 44)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            Spacer()
            Button {
                deadline.isDone ? library.reopen(deadline) : library.complete(deadline)
            } label: {
                Image(systemName: deadline.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(deadline.isDone ? AnyShapeStyle(.green) : AnyShapeStyle(.secondary))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(deadline.isDone ? "Reabrir" : "Concluir") \(deadline.title)")
        }
    }
}

struct NoPermissionBanner: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Label("Avisos desligados", systemImage: "exclamationmark.triangle").font(.subheadline.weight(.semibold))
            Text("Sem aviso 48h e 24h antes.").font(.footnote).foregroundStyle(.secondary)
            Button("Abrir Ajustes") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .buttonStyle(.borderless)
            .frame(minHeight: 44)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .background(Style.card, in: RoundedRectangle(cornerRadius: 18))
    }
}

#Preview("Próxima entrega") {
    PreviewData.component { NextDeadlineCard(deadline: $0, now: .now) }
}

#Preview("Atrasada, escuro") {
    PreviewData.component { OverdueStrip(deadline: $0, now: .now.addingTimeInterval(10 * 86_400)) }
        .preferredColorScheme(.dark)
}

#Preview("Linha") {
    PreviewData.component { DeadlineRow(deadline: $0, showsDate: true) }
}

#Preview("Linha concluída") {
    PreviewData.component {
        $0.isDone = true
        return DeadlineRow(deadline: $0, showsDate: true)
    }
}

#Preview("Sem permissão") {
    NoPermissionBanner().padding()
}
