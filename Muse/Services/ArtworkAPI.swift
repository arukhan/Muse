import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

enum ArtworkAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpStatus(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The gallery request is invalid."
        case .invalidResponse: return "The museum returned an unexpected response."
        case .httpStatus(429): return "Too many requests. Please try again in a moment."
        case .httpStatus(let code): return "The museum returned HTTP \(code)."
        }
    }
}

struct ArtworkAPI {
    private let session: URLSession
    private let fields = [
        "id", "title", "creators", "creation_date", "creation_date_earliest", "description",
        "images", "share_license_status", "type", "technique", "measurements", "culture", "department", "url"
    ]

    init(session: URLSession = .shared) { self.session = session }

    // MARK: - Public API

    func fetchArtworks(search: String) async throws -> [Artwork] {
        guard var components = URLComponents(string: "https://openaccess-api.clevelandart.org/api/artworks/") else {
            throw ArtworkAPIError.invalidURL
        }
        var items = [
            URLQueryItem(name: "cc0", value: nil),
            URLQueryItem(name: "limit", value: "50"),
            URLQueryItem(name: "fields", value: fields.joined(separator: ","))
        ]
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            items.append(URLQueryItem(name: "q", value: query))
        }
        components.queryItems = items
        guard let url = components.url else { throw ArtworkAPIError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await session.data(for: request)
        guard let response = response as? HTTPURLResponse else {
            throw ArtworkAPIError.invalidResponse
        }
        guard (200..<300).contains(response.statusCode) else {
            throw ArtworkAPIError.httpStatus(response.statusCode)
        }

        let result = try JSONDecoder().decode(ArtworkResponse.self, from: data)
        return result.data.map(\.artwork).filter(\.isOpenAccess)
    }
}
