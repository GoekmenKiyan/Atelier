import SwiftUI

struct FavoritesView: View {
    let onBrowse: () -> Void

    var body: some View {
        GalleryPage {
            GalleryHeading(title: "Favorites", subtitle: "Your personal collection")

            GalleryNotice(
                symbol: "heart",
                title: "No favorites yet",
                message: "Your saved artworks will appear here when saving becomes available.",
                onBrowse: onBrowse
            )
        }
        .toolbar(.hidden, for: .navigationBar)
    }
}
