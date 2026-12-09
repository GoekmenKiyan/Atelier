import Foundation

struct MetMuseumService: Sendable {
    private let objectsURL = URL(string: "https://collectionapi.metmuseum.org/public/collection/v1/objects")!
    private let loadData: @Sendable (URLRequest) async throws -> (Data, URLResponse)

    // Tests can supply a response here without calling the live API.
    init(loadData: @escaping @Sendable (URLRequest) async throws -> (Data, URLResponse) = {
        try await URLSession.shared.data(for: $0)
    }) {
        self.loadData = loadData
    }

    func artwork(id: Int) async throws -> Artwork {
        let url = objectsURL.appendingPathComponent(String(id))
        let data = try await data(from: url)
        let artwork = try JSONDecoder().decode(Artwork.self, from: data)
        guard artwork.id == id else {
            throw MetMuseumError.unexpectedArtwork
        }
        return artwork
    }

    func artworks(ids: [Int]) async throws -> [Artwork] {
        var artworks: [Artwork] = []
        // Load one record at a time and preserve the order from the ID list.
        for id in ids {
            try Task.checkCancellation()
            do {
                artworks.append(try await artwork(id: id))
            } catch MetMuseumError.httpStatus(404) {
                continue
            }
        }
        return artworks
    }

    func search(query: String) async throws -> [Artwork] {
        let limit = 6
        var components = URLComponents(string: "https://collectionapi.metmuseum.org/public/collection/v1.1/search")!
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "hasImages", value: "true"),
            URLQueryItem(name: "offset", value: "0"),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        // The server can read an unescaped plus sign as a space.
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        guard let url = components.url else { throw MetMuseumError.invalidRequest }

        let data = try await data(from: url)
        let result = try JSONDecoder().decode(SearchResult.self, from: data)
        let matchingIDs = result.objectIDs ?? []
        let firstIDs = Array(matchingIDs.prefix(limit))
        return try await artworks(ids: firstIDs)
    }

    private struct SearchResult: Decodable {
        let objectIDs: [Int]?
    }

    private func data(from url: URL) async throws -> Data {
        var request = URLRequest(url: url, timeoutInterval: 15)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await loadData(request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MetMuseumError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw MetMuseumError.httpStatus(httpResponse.statusCode)
        }

        return data
    }

    func randomPainting(excluding previousID: Int?) async throws -> Artwork {
        // Department 11 is European Paintings. The search sends only IDs.
        let url = URL(string: "https://collectionapi.metmuseum.org/public/collection/v1.1/search?departmentId=11&hasImages=true&limit=500")!
        let data = try await data(from: url)
        let result = try JSONDecoder().decode(SearchResult.self, from: data)
        let candidateIDs = (result.objectIDs ?? []).filter { $0 != previousID }.shuffled()

        // Stop at the first eligible painting and cap the number of detail requests.
        for id in candidateIDs.prefix(12) {
            try Task.checkCancellation()
            do {
                let artwork = try await artwork(id: id)
                if artwork.isPainting && artwork.imageURL != nil { return artwork }
            } catch MetMuseumError.httpStatus(404) {
                continue
            }
        }

        throw MetMuseumError.noDailyPainting
    }
}

enum MetMuseumError: Error, Equatable {
    case invalidRequest
    case invalidResponse
    case httpStatus(Int)
    case unexpectedArtwork
    case noDailyPainting

    static func message(for error: Error) -> String {
        switch error {
        case MetMuseumError.httpStatus(404):
            "The artwork record is currently unavailable."
        case MetMuseumError.noDailyPainting:
            "Today’s artwork is currently unavailable."
        case MetMuseumError.httpStatus(429):
            "The Met is receiving too many requests. Try again shortly."
        case URLError.notConnectedToInternet, URLError.networkConnectionLost:
            "Check your internet connection and try again."
        default:
            "The Met’s collection data couldn’t be loaded. Please try again."
        }
    }
}
