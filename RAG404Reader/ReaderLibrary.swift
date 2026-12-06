import Foundation
import Combine

struct SavedPhrase: Identifiable, Codable, Equatable {
    var id = UUID()
    var text: String
    var meaning: String
    var createdAt = Date()
    var isLearned = false
}

final class ReaderLibrary: ObservableObject {
    @Published var phrases: [SavedPhrase] = [] {
        didSet { save() }
    }

    private let storageKey = "rag404.reader.phrases.v2"

    init() { load() }

    func add(text: String, meaning: String) {
        let cleaned = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return }
        if phrases.contains(where: { $0.text.caseInsensitiveCompare(cleaned) == .orderedSame }) {
            return
        }
        phrases.insert(SavedPhrase(text: cleaned, meaning: meaning), at: 0)
    }

    func update(_ phrase: SavedPhrase) {
        guard let index = phrases.firstIndex(where: { $0.id == phrase.id }) else { return }
        phrases[index] = phrase
    }

    func delete(ids: [UUID]) {
        phrases.removeAll { ids.contains($0.id) }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(phrases) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([SavedPhrase].self, from: data) else { return }
        phrases = decoded
    }
}
