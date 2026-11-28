import SwiftUI

struct GalleryHeading: View {
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey

    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 54

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: titleSize, weight: .regular, design: .serif))
                .accessibilityAddTraits(.isHeader)

            Text(subtitle)
                .font(.subheadline)
                .foregroundStyle(GalleryTheme.mutedInk)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
