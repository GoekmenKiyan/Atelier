import SwiftUI

struct DiscoveryView: View {
    private enum LoadState {
        case loading
        case loaded([Artwork])
        case failed(String)
    }

    @Environment(\.scenePhase) private var scenePhase
    @State private var state: LoadState = .loading
    @State private var loadAttempt = 0
    @State private var date = Date.now

    private let museum = MetMuseumService()
    private let artworkIDs = [436535, 435882, 45434, 436121]

    var body: some View {
        GalleryPage {
            GalleryHeading(title: "Atelier", subtitle: "A space to discover art.")

            switch state {
            case .loading:
                ProgressView("Loading artwork from The Met…")
            case let .loaded(artworks):
                gallery(artworks)
            case let .failed(message):
                VStack(alignment: .leading, spacing: 8) {
                    Text(message)
                        .foregroundStyle(GalleryTheme.mutedInk)
                    Button("Try again") {
                        state = .loading
                        loadAttempt += 1
                    }
                    .buttonStyle(.bordered)
                }
            }

            NavigationLink {
                AboutAtelierView()
            } label: {
                HStack {
                    Text("About Atelier")
                    Spacer()
                    Image(systemName: "chevron.forward")
                        .accessibilityHidden(true)
                }
                .font(.subheadline.weight(.semibold))
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .overlay(alignment: .top) {
                    Divider()
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        // Refresh the selection at midnight and after returning from the background.
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            date = .now
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { date = .now }
        }
        .task(id: loadAttempt) {
            await loadArtworks()
        }
    }

    private func loadArtworks() async {
        guard !Task.isCancelled, case .loading = state else { return }

        do {
            let artworks = try await museum.artworks(ids: artworkIDs)
            guard !Task.isCancelled else { return }
            state = .loaded(artworks)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(MetMuseumError.message(for: error))
        }
    }

    private func gallery(_ artworks: [Artwork]) -> some View {
        // Count calendar days so a restart on the same day selects the same ID.
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        let dailyArtworkID = artworkIDs[day % artworkIDs.count]
        let otherArtworks = artworks.filter { $0.id != dailyArtworkID }

        return VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Artwork of the Day")
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(2)
                    .foregroundStyle(GalleryTheme.accent)
                    .accessibilityAddTraits(.isHeader)

                if let artwork = artworks.first(where: { $0.id == dailyArtworkID }) {
                    NavigationLink {
                        ArtworkDetailView(artwork: artwork)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            ArtworkImage(artwork: artwork)
                            Text(artwork.title ?? "Title unavailable")
                                .font(GalleryTheme.editorial(.title))
                                .lineLimit(3)
                            if let artist = artwork.artistName {
                                Text(artist)
                                    .font(.subheadline)
                                    .foregroundStyle(GalleryTheme.mutedInk)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("dailyArtwork")
                } else {
                    Text("Today’s artwork is currently unavailable.")
                        .foregroundStyle(GalleryTheme.mutedInk)
                }
            }

            if !otherArtworks.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("More from The Met")
                        .font(GalleryTheme.editorial(.title2))
                        .accessibilityAddTraits(.isHeader)

                    ForEach(otherArtworks) { artwork in
                        ArtworkRow(artwork: artwork)
                    }
                }
            }
        }
    }
}
