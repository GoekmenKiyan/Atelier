import SwiftUI

struct GalleryNotice: View {
    let symbol: String
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let onBrowse: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: symbol)
                .font(.title2)
                .foregroundStyle(GalleryTheme.accent)
                .frame(width: 52, height: 52)
                .background(GalleryTheme.canvas, in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(GalleryTheme.editorial(.title2))
                    .accessibilityAddTraits(.isHeader)

                Text(message)
                    .font(.body)
                    .foregroundStyle(GalleryTheme.mutedInk)
            }

            Button("Go to Discovery", action: onBrowse)
                .buttonStyle(.bordered)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(24)
        .background(GalleryTheme.surface, in: RoundedRectangle(cornerRadius: GalleryTheme.cornerRadius))
        .overlay {
            RoundedRectangle(cornerRadius: GalleryTheme.cornerRadius)
                .strokeBorder(GalleryTheme.rule)
                .allowsHitTesting(false)
        }
    }
}
