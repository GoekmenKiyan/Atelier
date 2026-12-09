import Foundation
import Observation

@MainActor
@Observable
final class DiscoveryViewModel {
    enum LoadState {
        case loading
        case loaded(Artwork)
        case failed(String)
    }

    private let museum = MetMuseumService()
    // The local gallery preview shows this same work.
    private let previewArtworkID = 436535

    private(set) var state: LoadState = .loading
    private(set) var loadAttempt = 0

    func loadArtwork() async {
        guard case .loading = state else { return }

        do {
            let artwork = try await museum.artwork(id: previewArtworkID)
            try Task.checkCancellation()
            state = .loaded(artwork)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(message(for: error))
        }
    }

    func retry() {
        guard case .failed = state else { return }
        state = .loading
        loadAttempt += 1
    }

    private func message(for error: Error) -> String {
        switch error {
        case MetMuseumError.httpStatus(404):
            "The artwork record is currently unavailable."
        case MetMuseumError.httpStatus(429):
            "The Met is receiving too many requests. Try again shortly."
        case URLError.notConnectedToInternet, URLError.networkConnectionLost:
            "Check your internet connection and try again."
        default:
            "The Met’s collection data couldn’t be loaded. Please try again."
        }
    }
}
