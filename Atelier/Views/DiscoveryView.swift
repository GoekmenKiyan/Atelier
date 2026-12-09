import SwiftUI

struct DiscoveryView: View {
    private enum LoadState {
        case loading
        case loaded(dailyArtwork: Artwork, otherArtworks: [Artwork])
        case failed(String)
    }

    @Environment(\.scenePhase) private var scenePhase
    @State private var state: LoadState = .loading
    @State private var loadAttempt = 0
    @State private var date = Date.now

    private let museum = MetMuseumService()
    private let featuredArtworkIDs = [436535, 435882, 45434, 436121]
    private let dailySelectionKey = "atelier.dailyArtwork"

    var body: some View {
        GalleryPage {
            GalleryHeading(title: "Atelier", subtitle: "A space to discover art.")

            switch state {
            case .loading:
                ProgressView("Loading artwork from The Met…")
            case let .loaded(dailyArtwork, otherArtworks):
                gallery(dailyArtwork, otherArtworks: otherArtworks)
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
            refreshDay()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshDay() }
        }
        .task(id: loadAttempt) {
            await loadArtworks()
        }
    }

    private func refreshDay() {
        let now = Date.now
        guard !Calendar.current.isDate(date, inSameDayAs: now) else { return }
        date = now
        state = .loading
        loadAttempt += 1
    }

    private func loadArtworks() async {
        guard !Task.isCancelled, case .loading = state else { return }

        do {
            let dailyArtwork = try await dailyArtwork(for: date)
            let otherIDs = featuredArtworkIDs.filter { $0 != dailyArtwork.id }.prefix(3)
            let otherArtworks = try await museum.artworks(ids: Array(otherIDs))
            guard !Task.isCancelled else { return }
            state = .loaded(dailyArtwork: dailyArtwork, otherArtworks: otherArtworks)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(MetMuseumError.message(for: error))
        }
    }

    private func dailyArtwork(for date: Date) async throws -> Artwork {
        let defaults = UserDefaults.standard
        let selection = defaults.dictionary(forKey: dailySelectionKey)
        let previousID = selection?["id"] as? Int
        if let savedDate = selection?["date"] as? Date, let previousID,
           Calendar.current.isDate(savedDate, inSameDayAs: date) {
            return try await museum.artwork(id: previousID)
        }

        let artwork = try await museum.randomPainting(excluding: previousID)
        try Task.checkCancellation()
        defaults.set(["date": date, "id": artwork.id], forKey: dailySelectionKey)
        return artwork
    }

    private func gallery(_ artwork: Artwork, otherArtworks: [Artwork]) -> some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Artwork of the Day")
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(2)
                    .foregroundStyle(GalleryTheme.accent)
                    .accessibilityAddTraits(.isHeader)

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
