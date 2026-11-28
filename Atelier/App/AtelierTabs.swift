import SwiftUI

struct AtelierTabs: View {
    private enum Section: Hashable {
        case discovery
        case search
        case favorites
    }

    @State private var selectedSection: Section = .discovery

    var body: some View {
        TabView(selection: $selectedSection) {
            NavigationStack {
                DiscoveryView()
            }
            .tabItem { Label("Discovery", systemImage: "photo.artframe") }
            .tag(Section.discovery)

            NavigationStack {
                SearchView(onBrowse: showDiscovery)
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }
            .tag(Section.search)

            NavigationStack {
                FavoritesView(onBrowse: showDiscovery)
            }
            .tabItem { Label("Favorites", systemImage: "heart") }
            .tag(Section.favorites)
        }
    }

    private func showDiscovery() {
        selectedSection = .discovery
    }
}
