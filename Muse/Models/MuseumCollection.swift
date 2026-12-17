import Foundation

struct MuseumCollection: Codable, Equatable, Identifiable {
    let id: UUID
    var name: String
    var note: String
    var artworks: [Artwork]
}

struct MuseumData: Codable {
    var favorites: [Artwork] = []
    var collections: [MuseumCollection] = []
}

struct CollectionDraft {
    let name: String
    let note: String
    let existingID: UUID?
}
