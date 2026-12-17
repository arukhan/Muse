import Foundation

final class MuseumStore {
    static let shared = MuseumStore()
    private let defaults: UserDefaults
    private let key = "muse.museum.cleveland.v1"
    private(set) var data = MuseumData()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let saved = defaults.data(forKey: key),
           let decoded = try? JSONDecoder().decode(MuseumData.self, from: saved) {
            data = decoded
        }
    }

    func isFavorite(_ artwork: Artwork) -> Bool {
        data.favorites.contains { $0.id == artwork.id }
    }

    func toggleFavorite(_ artwork: Artwork) {
        if isFavorite(artwork) {
            data.favorites.removeAll { $0.id == artwork.id }
        } else {
            data.favorites.insert(artwork, at: 0)
        }
        persist()
    }

    @discardableResult
    func add(_ artwork: Artwork, to draft: CollectionDraft) -> String {
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let index = data.collections.firstIndex {
            $0.id == draft.existingID || $0.name.caseInsensitiveCompare(name) == .orderedSame
        }

        if let index {
            if !data.collections[index].artworks.contains(where: { $0.id == artwork.id }) {
                data.collections[index].artworks.append(artwork)
            }
            persist()
            return data.collections[index].name
        }

        let collection = MuseumCollection(id: UUID(), name: name, note: draft.note, artworks: [artwork])
        data.collections.insert(collection, at: 0)
        persist()
        return collection.name
    }

    func removeArtwork(id: Int, from collectionID: UUID) {
        guard let index = data.collections.firstIndex(where: { $0.id == collectionID }) else { return }
        data.collections[index].artworks.removeAll { $0.id == id }
        persist()
    }

    func deleteCollection(id: UUID) {
        data.collections.removeAll { $0.id == id }
        persist()
    }

    private func persist() {
        if let encoded = try? JSONEncoder().encode(data) {
            defaults.set(encoded, forKey: key)
        }
    }
}
