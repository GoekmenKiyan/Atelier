import Foundation

struct MetMuseumService: Sendable {
    private let objectsURL = URL(string: "https://collectionapi.metmuseum.org/public/collection/v1/objects")!
    private let loadData: @Sendable (URLRequest) async throws -> (Data, URLResponse)

    init(loadData: @escaping @Sendable (URLRequest) async throws -> (Data, URLResponse) = {
        try await URLSession.shared.data(for: $0)
    }) {
        self.loadData = loadData
    }

    func artwork(id: Int) async throws -> Artwork {
        let url = objectsURL.appendingPathComponent(String(id))
        var request = URLRequest(url: url, timeoutInterval: 15)
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await loadData(request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MetMuseumError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw MetMuseumError.httpStatus(httpResponse.statusCode)
        }

        let artwork = try JSONDecoder().decode(Artwork.self, from: data)
        guard artwork.id == id else {
            throw MetMuseumError.unexpectedArtwork
        }
        return artwork
    }
}

enum MetMuseumError: Error, Equatable {
    case invalidResponse
    case httpStatus(Int)
    case unexpectedArtwork
}
