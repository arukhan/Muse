import Foundation

enum ArtworkSort: Int, CaseIterable {
    case relevance, newest, oldest
}

struct GalleryFilters: Equatable {
    var imagesOnly = true
    var paintingsOnly = false
    var sort = ArtworkSort.relevance

    func apply(to artworks: [Artwork]) -> [Artwork] {
        let matching = artworks.filter {
            (!imagesOnly || $0.imageURL != nil) &&
            (!paintingsOnly || $0.artworkType == "Painting")
        }
        switch sort {
        case .relevance:
            return matching
        case .newest:
            return matching.sorted {
                ($0.dateStart ?? Int.min) > ($1.dateStart ?? Int.min)
            }
        case .oldest:
            return matching.sorted {
                ($0.dateStart ?? Int.max) < ($1.dateStart ?? Int.max)
            }
        }
    }
}
