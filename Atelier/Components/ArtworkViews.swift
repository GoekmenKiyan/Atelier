import SwiftUI

struct ArtworkImage: View {
    let artwork: Artwork
    var thumbnail = false

    var body: some View {
        Group {
            if let url = artwork.imageURL {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        picture(image)
                    } else {
                        fallback
                    }
                }
            } else {
                fallback
            }
        }
        .clipShape(.rect(cornerRadius: thumbnail ? 10 : GalleryTheme.cornerRadius))
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var fallback: some View {
        if artwork.id == 436535 {
            picture(Image("WheatField"))
        } else if thumbnail {
            placeholder.frame(width: 64, height: 64)
        } else {
            placeholder.aspectRatio(4.0 / 3.0, contentMode: .fit)
        }
    }

    private var placeholder: some View {
        GalleryTheme.surface.overlay {
            Image(systemName: "photo")
                .font(thumbnail ? .body : .title2)
                .foregroundStyle(GalleryTheme.mutedInk)
        }
    }

    private func picture(_ image: Image) -> some View {
        image
            .resizable()
            .aspectRatio(contentMode: thumbnail ? .fill : .fit)
            .frame(width: thumbnail ? 64 : nil, height: thumbnail ? 64 : nil)
            .clipped()
    }
}

struct ArtworkRow: View {
    let artwork: Artwork

    var body: some View {
        NavigationLink {
            ArtworkDetailView(artwork: artwork)
        } label: {
            HStack(spacing: 12) {
                ArtworkImage(artwork: artwork, thumbnail: true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(artwork.title ?? "Title unavailable")
                        .font(GalleryTheme.editorial(.headline))
                        .lineLimit(2)
                    if let artist = artwork.artistName {
                        Text(artist)
                            .font(.subheadline)
                            .foregroundStyle(GalleryTheme.mutedInk)
                    }
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(GalleryTheme.mutedInk)
                    .accessibilityHidden(true)
            }
            .padding(10)
            .background(GalleryTheme.surface, in: .rect(cornerRadius: 14))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
