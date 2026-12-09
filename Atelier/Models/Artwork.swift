import Foundation

struct Artwork: Decodable, Identifiable, Sendable {
    let id: Int
    let title: String?
    let artistName: String?
    let date: String?
    let medium: String?
    let imageURL: URL?

    private enum CodingKeys: String, CodingKey {
        case id = "objectID"
        case title
        case artistName = "artistDisplayName"
        case date = "objectDate"
        case medium
        case isPublicDomain
        case primaryImageSmall
        case primaryImage
    }

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)

        func text(_ key: CodingKeys) throws -> String? {
            let value = try fields.decodeIfPresent(String.self, forKey: key)?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return value?.isEmpty == false ? value : nil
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

        let isPublicDomain = try fields.decodeIfPresent(Bool.self, forKey: .isPublicDomain) ?? false
        if isPublicDomain {
            imageURL = try httpsURL(.primaryImageSmall) ?? httpsURL(.primaryImage)
        } else {
            imageURL = nil
        }
    }
}
