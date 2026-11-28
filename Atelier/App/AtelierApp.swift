import SwiftUI

@main
struct AtelierApp: App {
    var body: some Scene {
        WindowGroup {
            AtelierTabs()
                .tint(GalleryTheme.accent)
        }
    }
}
