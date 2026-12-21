import Foundation

/// The card file of docs/API.md: reading and validation, nothing is written here.
struct DeckFile {
    static let maxBytes = 5 * 1_000_000
    static let maxCards = 5000

    struct Deck: Decodable {
        var subject: String
        var cards: [Entry]
    }

    struct Entry: Decodable {
        var id: String
        var front: String
        var back: String
    }

    private struct Header: Decodable {
        var formatVersion: Int
    }

    private struct Body: Decodable {
        var decks: [Deck]
    }

    enum Failure: LocalizedError, Equatable {
        case unreadable
        case tooLarge
        case invalid
        case unsupportedVersion
        case empty
        case unnamedDeck(position: Int)
        case invalidCard(subject: String, position: Int, field: String)
        case duplicateID(String)

        var errorDescription: String? {
            switch self {
            case .unreadable: "Não foi possível abrir o arquivo. Baixe-o no app Arquivos e tente de novo."
            case .tooLarge: "Arquivo grande demais. Divida por disciplina."
            case .invalid: "O arquivo não é um baralho válido. Gere de novo."
            case .unsupportedVersion: "Versão de formato não suportada. Atualize o app ou o script."
            case .empty: "O arquivo não tem cartões."
            case .unnamedDeck(let position): "Cartão inválido: baralho \(position), campo subject."
            case let .invalidCard(subject, position, field):
                "Cartão inválido: \(subject), cartão \(position), campo \(field)."
            case .duplicateID(let id): "ID repetido: \(id)."
            }
        }
    }

    /// Trimmed and valid decks, in file order.
    let decks: [Deck]

    init(contentsOf url: URL) throws {
        // False for files that need no security scope; the read below tells whether it worked.
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize else { throw Failure.unreadable }
        guard size <= Self.maxBytes else { throw Failure.tooLarge }
        guard let data = try? Data(contentsOf: url) else { throw Failure.unreadable }
        try self.init(data: data)
    }

    init(data: Data) throws {
        guard data.count <= Self.maxBytes else { throw Failure.tooLarge }
        let decoder = JSONDecoder()
        // The version comes first: a future format must not be reported as a broken file.
        guard String(data: data, encoding: .utf8) != nil,
              let header = try? decoder.decode(Header.self, from: data)
        else { throw Failure.invalid }
        guard header.formatVersion == 1 else { throw Failure.unsupportedVersion }
        guard var decks = try? decoder.decode(Body.self, from: data).decks else { throw Failure.invalid }
        guard !decks.isEmpty, decks.allSatisfy({ !$0.cards.isEmpty }) else { throw Failure.empty }
        guard decks.reduce(0, { $0 + $1.cards.count }) <= Self.maxCards else { throw Failure.tooLarge }

        try Self.clean(&decks)
        self.decks = decks
    }

    /// Trims every text and refuses the first invalid card or repeated ID.
    private static func clean(_ decks: inout [Deck]) throws {
        var seen: Set<String> = []
        for deckIndex in decks.indices {
            let subject = trimmed(decks[deckIndex].subject)
            guard !subject.isEmpty else { throw Failure.unnamedDeck(position: deckIndex + 1) }
            decks[deckIndex].subject = subject
            for index in decks[deckIndex].cards.indices {
                var card = decks[deckIndex].cards[index]
                card.id = trimmed(card.id)
                card.front = trimmed(card.front)
                card.back = trimmed(card.back)
                let field = !isValid(id: card.id) ? "id" : card.front.isEmpty ? "front"
                    : card.back.isEmpty ? "back" : nil
                if let field {
                    throw Failure.invalidCard(subject: subject, position: index + 1, field: field)
                }
                guard seen.insert(card.id).inserted else { throw Failure.duplicateID(card.id) }
                decks[deckIndex].cards[index] = card
            }
        }
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func isValid(id: String) -> Bool {
        (1...64).contains(id.unicodeScalars.count) && id.unicodeScalars.allSatisfy {
            $0.isASCII && (CharacterSet.alphanumerics.contains($0) || "._-".unicodeScalars.contains($0))
        }
    }
}
