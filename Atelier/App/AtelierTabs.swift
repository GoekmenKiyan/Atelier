import SwiftUI

struct AtelierTabs: View {
    var body: some View {
        TabView {
            NavigationStack {
                DiscoveryView()
            }
            .tabItem { Label("Discovery", systemImage: "photo.artframe") }

            NavigationStack {
                SearchView()
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }
        }
    }
}
