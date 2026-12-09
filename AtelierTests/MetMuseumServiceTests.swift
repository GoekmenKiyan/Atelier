import Foundation
import XCTest
@testable import Atelier

final class MetMuseumServiceTests: XCTestCase {
    func testSearchUsesCurrentEndpointAndLoadsAtMostSixInResultOrder() async throws {
        let service = MetMuseumService { request in
            let url = try XCTUnwrap(request.url)
            if url.path.hasSuffix("/search") {
                let query = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
                XCTAssertEqual(url.path, "/public/collection/v1.1/search")
                XCTAssertEqual(query.queryItems?.first(where: { $0.name == "q" })?.value, "A+B & Cézanne")
                XCTAssertEqual(query.queryItems?.first(where: { $0.name == "limit" })?.value, "6")
                XCTAssertTrue(url.absoluteString.contains("A%2BB"))
                return try Self.response(url: url, status: 200, json: #"{"objectIDs":[8,2,6,3,7,5,4]}"#)
            }
            let id = try XCTUnwrap(Int(url.lastPathComponent))
            XCTAssertNotEqual(id, 4)
            return try Self.response(url: url, status: 200, json: "{\"objectID\":\(id)}")
        }

        let results = try await service.search(query: "A+B & Cézanne")
        XCTAssertEqual(results.map(\.id), [8, 2, 6, 3, 7, 5])
    }

    func testSearchWithNullObjectIDsReturnsAnEmptyList() async throws {
        let service = MetMuseumService { request in
            let url = try XCTUnwrap(request.url)
            XCTAssertEqual(url.lastPathComponent, "search")
            return try Self.response(url: url, status: 200, json: #"{"total":0,"objectIDs":null}"#)
        }

        let results = try await service.search(query: "unknown artwork")
        XCTAssertTrue(results.isEmpty)
    }

    func testRequestsObjectEndpointAndReturnsDecodedArtwork() async throws {
        let service = MetMuseumService { request in
            let url = try XCTUnwrap(request.url)
            XCTAssertEqual(url.absoluteString, "https://collectionapi.metmuseum.org/public/collection/v1/objects/436535")
            XCTAssertEqual(request.httpMethod, "GET")
            XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "application/json")
            return try Self.response(url: url, status: 200, json: #"{"objectID":436535,"title":"Wheat Field with Cypresses"}"#)
        }

        let artwork = try await service.artwork(id: 436535)
        XCTAssertEqual(artwork.title, "Wheat Field with Cypresses")
    }

    func testRejectsHTTPErrorBeforeAttemptingToDecodeBody() async throws {
        let service = MetMuseumService { request in
            try Self.response(url: XCTUnwrap(request.url), status: 429, json: "Too many requests")
        }

        do {
            _ = try await service.artwork(id: 436535)
            XCTFail("Expected an HTTP error.")
        } catch let error as MetMuseumError {
            XCTAssertEqual(error, .httpStatus(429))
        }
    }

    func testRejectsResponseWithoutArtworkID() async throws {
        let service = MetMuseumService { request in
            try Self.response(url: XCTUnwrap(request.url), status: 200, json: #"{"title":"Gallery preview"}"#)
        }

        do {
            _ = try await service.artwork(id: 436535)
            XCTFail("Expected a decoding error.")
        } catch DecodingError.keyNotFound(let key, _) {
            XCTAssertEqual(key.stringValue, "objectID")
        }
    }

    func testRejectsResponseForDifferentArtwork() async throws {
        let service = MetMuseumService { request in
            try Self.response(url: XCTUnwrap(request.url), status: 200, json: #"{"objectID":1}"#)
        }

        do {
            _ = try await service.artwork(id: 436535)
            XCTFail("Expected an unexpected-artwork error.")
        } catch let error as MetMuseumError {
            XCTAssertEqual(error, .unexpectedArtwork)
        }
    }

    func testPreservesConnectionError() async throws {
        let service = MetMuseumService { _ in
            throw URLError(.notConnectedToInternet)
        }

        do {
            _ = try await service.artwork(id: 436535)
            XCTFail("Expected a connection error.")
        } catch let error as URLError {
            XCTAssertEqual(error.code, .notConnectedToInternet)
        }
    }

    private static func response(url: URL, status: Int, json: String) throws -> (Data, HTTPURLResponse) {
        let response = try XCTUnwrap(HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil))
        return (Data(json.utf8), response)
    }

    func testDailyPaintingSearchExcludesPreviouslySelectedID() async throws {
        let service = MetMuseumService { request in
            let url = try XCTUnwrap(request.url)
            if url.lastPathComponent == "search" {
                XCTAssertEqual(url.path, "/public/collection/v1.1/search")
                XCTAssertEqual(url.query, "departmentId=11&hasImages=true&limit=500")
                return try Self.response(url: url, status: 200, json: #"{"objectIDs":[1,2]}"#)
            }
            XCTAssertEqual(url.lastPathComponent, "2")
            return try Self.response(url: url, status: 200, json: """
            {
              "objectID": 2,
              "classification": "Paintings",
              "isPublicDomain": true,
              "primaryImageSmall": "https://images.metmuseum.org/file.jpg"
            }
            """)
        }

        let painting = try await service.randomPainting(excluding: 1)
        XCTAssertEqual(painting.id, 2)
    }

    func testDailyPaintingSkipsNonPaintingsAndRestrictedImages() async throws {
        let service = MetMuseumService { request in
            let url = try XCTUnwrap(request.url)
            switch url.lastPathComponent {
            case "search":
                return try Self.response(url: url, status: 200, json: #"{"objectIDs":[1,2,3]}"#)
            case "1":
                return try Self.response(url: url, status: 200, json: """
                {
                  "objectID": 1,
                  "classification": "Frames",
                  "isPublicDomain": true,
                  "primaryImageSmall": "https://images.metmuseum.org/frame.jpg"
                }
                """)
            case "2":
                return try Self.response(url: url, status: 200, json: """
                {
                  "objectID": 2,
                  "classification": "Paintings",
                  "isPublicDomain": false,
                  "primaryImageSmall": "https://images.metmuseum.org/painting.jpg"
                }
                """)
            default:
                return try Self.response(url: url, status: 404, json: "Missing object")
            }
        }

        do {
            _ = try await service.randomPainting(excluding: nil)
            XCTFail("Expected no eligible painting.")
        } catch let error as MetMuseumError {
            XCTAssertEqual(error, .noDailyPainting)
        }
    }
}
