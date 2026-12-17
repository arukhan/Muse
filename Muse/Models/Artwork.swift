import Foundation

struct Artwork: Codable, Equatable {
    let id: Int
    let title: String
    let artistDisplay: String?
    let dateDisplay: String?
    let dateStart: Int?
    let description: String?
    let webImageURL: String?
    let isOpenAccess: Bool
    let artworkType: String?
    let style: String?
    let medium: String?
    let dimensions: String?
    let origin: String?
    let department: String?
    let recordURL: String?

    var artist: String { artistDisplay?.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "Unknown artist" }
    var date: String { dateDisplay?.nilIfEmpty ?? "Date unknown" }

    var imageURL: URL? {
        guard isOpenAccess, let webImageURL, let url = URL(string: webImageURL),
              url.scheme == "https", url.host != nil else { return nil }
        return url
    }

    var museumURL: URL? {
        guard let recordURL, let url = URL(string: recordURL), url.scheme == "https" else { return nil }
        return url
    }

    var plainDescription: String {
        guard let description, !description.isEmpty else {
            return "No description is currently available for this artwork."
        }
        let text = description
            .replacingOccurrences(of: "</p>", with: "\n\n", options: .caseInsensitive)
            .replacingOccurrences(of: "<br\\s*/?>", with: "\n", options: [.regularExpression, .caseInsensitive])
            .replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return text.nilIfEmpty ?? "No description is currently available for this artwork."
    }
}

extension String {
    var nilIfEmpty: String? { isEmpty ? nil : self }
}

struct ArtworkResponse: Decodable {
    let data: [ClevelandArtwork]
}

struct ClevelandArtwork: Decodable {
    let id: Int
    let title: String
    let creators: [Creator]?
    let creationDate: String?
    let creationDateEarliest: Int?
    let description: String?
    let images: Images?
    let shareLicenseStatus: String?
    let type: String?
    let technique: String?
    let measurements: String?
    let culture: [String]?
    let department: String?
    let url: String?

    struct Creator: Decodable { let description: String? }
    struct Images: Decodable {
        let web: WebImage?
        struct WebImage: Decodable { let url: String? }
    }

    enum CodingKeys: String, CodingKey {
        case id, title, creators, description, images, type, technique, measurements, culture, department, url
        case creationDate = "creation_date"
        case creationDateEarliest = "creation_date_earliest"
        case shareLicenseStatus = "share_license_status"
    }

    var artwork: Artwork {
        Artwork(id: id, title: title,
                artistDisplay: creators?.compactMap { $0.description?.nilIfEmpty }.joined(separator: "; "),
                dateDisplay: creationDate, dateStart: creationDateEarliest,
                description: description, webImageURL: images?.web?.url,
                isOpenAccess: shareLicenseStatus == "CC0", artworkType: type,
                style: nil, medium: technique, dimensions: measurements,
                origin: culture?.joined(separator: "; ").nilIfEmpty,
                department: department, recordURL: url)
    }
}
