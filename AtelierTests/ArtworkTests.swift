import Foundation
import XCTest
@testable import Atelier

final class ArtworkTests: XCTestCase {
    func testDecodesMetMetadataAndPrefersSmallerPublicDomainImage() throws {
        let artwork = try decode("""
        {
          "objectID": 436535,
          "title": "Wheat Field with Cypresses",
          "artistDisplayName": "Vincent van Gogh",
          "objectDate": "1889",
          "medium": "Oil on canvas",
          "repository": "Metropolitan Museum of Art, New York, NY",
          "isPublicDomain": true,
          "primaryImage": "https://images.metmuseum.org/CRDImages/ep/original/DP-42549-001.jpg",
          "primaryImageSmall": "https://images.metmuseum.org/CRDImages/ep/web-large/DP-42549-001.jpg"
        }
        """)

        XCTAssertEqual(artwork.id, 436535)
        XCTAssertEqual(artwork.title, "Wheat Field with Cypresses")
        XCTAssertEqual(artwork.artistName, "Vincent van Gogh")
        XCTAssertEqual(artwork.date, "1889")
        XCTAssertEqual(artwork.medium, "Oil on canvas")
        XCTAssertEqual(artwork.collection, "Metropolitan Museum of Art, New York, NY")
        XCTAssertEqual(artwork.imageURL?.path, "/CRDImages/ep/web-large/DP-42549-001.jpg")
    }

    func testHandlesAbsentNullAndBlankFields() throws {
        let artwork = try decode("""
        {
          "objectID": 1,
          "title": null,
          "artistDisplayName": " ",
          "medium": "  Ink  ",
          "isPublicDomain": true,
          "primaryImageSmall": "",
          "primaryImage": null
        }
        """)

        XCTAssertNil(artwork.title)
        XCTAssertNil(artwork.artistName)
        XCTAssertNil(artwork.date)
        XCTAssertEqual(artwork.medium, "Ink")
        XCTAssertNil(artwork.imageURL)
    }

    func testUsesOriginalImageWhenThumbnailURLIsUnusable() throws {
        let artwork = try decode("""
        {
          "objectID": 1,
          "isPublicDomain": true,
          "primaryImageSmall": "//images.metmuseum.org/file.jpg",
          "primaryImage": "https://images.metmuseum.org/original.jpg"
        }
        """)

        XCTAssertEqual(artwork.imageURL?.path, "/original.jpg")
    }

    func testRequiresPublicDomainFlagToUseImage() throws {
        let restricted = try decode("""
        {"objectID": 1, "isPublicDomain": false, "primaryImageSmall": "https://images.metmuseum.org/file.jpg"}
        """)
        let unknown = try decode("""
        {"objectID": 1, "primaryImageSmall": "https://images.metmuseum.org/file.jpg"}
        """)

        XCTAssertNil(restricted.imageURL)
        XCTAssertNil(unknown.imageURL)
    }

    private func decode(_ json: String) throws -> Artwork {
        try JSONDecoder().decode(Artwork.self, from: Data(json.utf8))
    }
}
