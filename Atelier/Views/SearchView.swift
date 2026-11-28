import SwiftUI

struct SearchView: View {
    let onBrowse: () -> Void

    var body: some View {
        GalleryPage {
            GalleryHeading(title: "Search", subtitle: "Artworks and artists")

            GalleryNotice(
                symbol: "magnifyingglass",
                title: "Search is coming",
                message: "For now, you can see a work from The Met in Discovery.",
                onBrowse: onBrowse
            )
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}
