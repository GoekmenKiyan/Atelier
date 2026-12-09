import Foundation

struct Artwork: Decodable, Identifiable, Sendable {
    let id: Int
    let title: String?
    let artistName: String?
    let date: String?
    let medium: String?
    let collection: String?
    let imageURL: URL?
    let isPainting: Bool

    private enum CodingKeys: String, CodingKey {
        case id = "objectID"
        case title
        case artistName = "artistDisplayName"
        case date = "objectDate"
        case medium
        case collection = "repository"
        case isPublicDomain
        case primaryImageSmall
        case primaryImage
        case classification
    }

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)

        func text(_ key: CodingKeys) throws -> String? {
            guard let rawValue = try fields.decodeIfPresent(String.self, forKey: key) else {
                return nil
            }
            let value = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
            return value.isEmpty ? nil : value
        }

        func httpsURL(_ key: CodingKeys) throws -> URL? {
            guard let value = try text(key), let url = URL(string: value),
                  url.scheme?.lowercased() == "https", let host = url.host, !host.isEmpty else {
                return nil
            }
            return url
        }

        id = try fields.decode(Int.self, forKey: .id)
        title = try text(.title)
        artistName = try text(.artistName)
        date = try text(.date)
        medium = try text(.medium)
        collection = try text(.collection)
        isPainting = try text(.classification) == "Paintings"

        // Use remote images only when the Met explicitly marks the work as public domain.
        let isPublicDomain = try fields.decodeIfPresent(Bool.self, forKey: .isPublicDomain) ?? false
        if isPublicDomain {
            imageURL = try httpsURL(.primaryImageSmall) ?? httpsURL(.primaryImage)
        } else {
            imageURL = nil
        }
    }
}
