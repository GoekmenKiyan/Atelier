import SwiftUI

@MainActor
struct DiscoveryView: View {
    @State private var model = DiscoveryViewModel()

    private var artwork: Artwork? {
        guard case let .loaded(artwork) = model.state else { return nil }
        return artwork
    }

    private var artistAndDate: String {
        guard let artwork else { return "Vincent van Gogh, 1889" }
        return [artwork.artistName, artwork.date].compactMap { $0 }.joined(separator: ", ")
    }

    var body: some View {
        GalleryPage {
            GalleryHeading(title: "Atelier", subtitle: "A space to discover art.")

            VStack(alignment: .leading, spacing: 12) {
                Text("Gallery preview")
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .tracking(2)
                    .foregroundStyle(GalleryTheme.accent)
                    .accessibilityAddTraits(.isHeader)

                previewImage

                VStack(alignment: .leading, spacing: 5) {
                    Text(artwork?.title ?? "Wheat Field with Cypresses")
                        .font(GalleryTheme.editorial(.title))
                        .accessibilityAddTraits(.isHeader)

                    if !artistAndDate.isEmpty {
                        Text(artistAndDate)
                            .font(.subheadline)
                            .foregroundStyle(GalleryTheme.mutedInk)
                    }

                    if let medium = artwork?.medium {
                        Text(medium)
                            .font(.subheadline)
                            .foregroundStyle(GalleryTheme.mutedInk)
                    }
                }

                loadStatus
            }

            NavigationLink {
                AboutAtelierView()
            } label: {
                HStack(spacing: 16) {
                    Text("About Atelier")
                        .font(.subheadline.weight(.semibold))
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.forward")
                        .font(.footnote.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(GalleryTheme.rule)
                        .frame(height: 1)
                        .allowsHitTesting(false)
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .task(id: model.loadAttempt) {
            await model.loadArtwork()
        }
    }

    @ViewBuilder
    private var previewImage: some View {
        if let url = artwork?.imageURL {
            AsyncImage(url: url) { phase in
                framedImage(phase.image ?? Image("WheatField"))
            }
        } else {
            framedImage(Image("WheatField"))
        }
    }

    private func framedImage(_ image: Image) -> some View {
        image
            .resizable()
            .aspectRatio(contentMode: .fit)
            .clipShape(.rect(cornerRadius: GalleryTheme.cornerRadius))
            .accessibilityLabel("A golden wheat field and dark cypresses beneath a swirling sky.")
    }

    @ViewBuilder
    private var loadStatus: some View {
        switch model.state {
        case .loading:
            ProgressView("Loading artwork from The Met…")
                .font(.footnote)
        case .loaded:
            EmptyView()
        case let .failed(message):
            VStack(alignment: .leading, spacing: 8) {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(GalleryTheme.mutedInk)

                Button("Try again", action: model.retry)
                    .buttonStyle(.bordered)
            }
        }
    }
}
