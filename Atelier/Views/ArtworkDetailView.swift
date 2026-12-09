import SwiftUI

struct ArtworkDetailView: View {
    let artwork: Artwork

    var body: some View {
        GalleryPage {
            ArtworkImage(artwork: artwork)

            VStack(alignment: .leading, spacing: 8) {
                Text(artwork.title ?? "Title unavailable")
                    .font(GalleryTheme.editorial(.largeTitle))
                    .accessibilityAddTraits(.isHeader)
                if let artist = artwork.artistName {
                    Text(artist)
                        .font(.headline)
                        .foregroundStyle(GalleryTheme.mutedInk)
                }
            }

            VStack(alignment: .leading, spacing: 16) {
                if let date = artwork.date {
                    metadata("Date", value: date)
                }
                if let medium = artwork.medium {
                    metadata("Medium", value: medium)
                }
                if let collection = artwork.collection {
                    metadata("Collection", value: collection)
                }
            }
        }
        .navigationTitle("Artwork")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar(.hidden, for: .tabBar)
    }

    private func metadata(_ label: LocalizedStringKey, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(GalleryTheme.accent)
            Text(value)
                .font(.body)
        }
        .accessibilityElement(children: .combine)
    }
}
