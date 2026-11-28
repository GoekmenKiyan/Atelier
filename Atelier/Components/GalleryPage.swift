import SwiftUI

struct GalleryPage<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28, content: content)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, GalleryTheme.pageInset)
                .padding(.top, 24)
                .padding(.bottom, 32)
                .frame(maxWidth: GalleryTheme.contentWidth)
                .frame(maxWidth: .infinity)
        }
        .background(GalleryTheme.canvas.ignoresSafeArea())
        .foregroundStyle(GalleryTheme.ink)
    }
}
