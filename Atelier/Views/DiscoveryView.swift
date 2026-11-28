import SwiftUI

struct DiscoveryView: View {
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

                Image("WheatField")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .clipShape(.rect(cornerRadius: GalleryTheme.cornerRadius))
                    .accessibilityLabel("A golden wheat field and dark cypresses beneath a swirling sky.")

                VStack(alignment: .leading, spacing: 5) {
                    Text("Wheat Field with Cypresses")
                        .font(GalleryTheme.editorial(.title))
                        .accessibilityAddTraits(.isHeader)

                    Text("Vincent van Gogh, 1889")
                        .font(.subheadline)
                        .foregroundStyle(GalleryTheme.mutedInk)
                }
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
    }
}
