import SwiftUI

struct SearchView: View {
    private enum SearchState {
        case idle
        case loading(String)
        case results([Artwork])
        case failed(String)
    }

    @State private var query = ""
    @State private var searchAttempt = 0
    @State private var state: SearchState = .idle
    @FocusState private var searchFieldFocused: Bool

    private let museum = MetMuseumService()

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        GalleryPage {
            GalleryHeading(title: "Search", subtitle: "Explore The Met’s collection.")

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(GalleryTheme.accent)
                        .accessibilityHidden(true)
                    TextField("Artwork title or artist", text: $query)
                        .focused($searchFieldFocused)
                        .submitLabel(.search)
                        .onSubmit(submitSearch)
                }
                .padding(14)
                .background(GalleryTheme.surface, in: .rect(cornerRadius: 12))

                Button(action: submitSearch) {
                    Text("Search")
                        .foregroundStyle(GalleryTheme.canvas)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(trimmedQuery.isEmpty)
                .accessibilityIdentifier("submitSearch")
            }

            switch state {
            case .idle:
                EmptyView()
            case .loading:
                ProgressView("Searching The Met…")
            case let .results(artworks):
                if artworks.isEmpty {
                    Text("No artworks found. Try a different title or artist.")
                        .foregroundStyle(GalleryTheme.mutedInk)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(artworks) { artwork in
                            ArtworkRow(artwork: artwork)
                        }
                    }
                }
            case let .failed(message):
                Text(message)
                    .foregroundStyle(GalleryTheme.mutedInk)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: searchAttempt) {
            await loadResults()
        }
    }

    private func submitSearch() {
        let term = trimmedQuery
        guard !term.isEmpty else { return }
        searchFieldFocused = false
        state = .loading(term)
        // A new task ID also restarts a search for the same term.
        searchAttempt += 1
    }

    private func loadResults() async {
        guard !Task.isCancelled, case let .loading(term) = state else { return }

        do {
            let artworks = try await museum.search(query: term)
            guard !Task.isCancelled else { return }
            state = .results(artworks)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(MetMuseumError.message(for: error))
        }
    }
}
