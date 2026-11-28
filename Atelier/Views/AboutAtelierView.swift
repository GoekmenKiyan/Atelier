import SwiftUI

struct AboutAtelierView: View {
    private let museumArtworkURL = URL(string: "https://www.metmuseum.org/art/collection/search/436535")!

    var body: some View {
        GalleryPage {
            Text("Atelier is a gallery for discovering art and spending time with individual works.")
                .font(GalleryTheme.editorial(.title2))

            VStack(alignment: .leading, spacing: 8) {
                Text("Image credit")
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)

                Text("Wheat Field with Cypresses by Vincent van Gogh. The Metropolitan Museum of Art, Open Access (public domain).")
                    .foregroundStyle(GalleryTheme.mutedInk)

                Link(destination: museumArtworkURL) {
                    Label("View artwork at The Met", systemImage: "arrow.up.right")
                        .font(.subheadline.weight(.semibold))
                        .frame(minHeight: 44)
                }
                .foregroundStyle(GalleryTheme.accent)
            }
        }
        .navigationTitle("About Atelier")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}
