import SwiftUI

@main
struct LocalEventFinderTVApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var eventStore = EventStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(eventStore)
        }
    }
}

// MARK: - ContentView

struct ContentView: View {
    @EnvironmentObject private var eventStore: EventStore
    @State private var selection: Tab = .home
    
    enum Tab: String, CaseIterable, Identifiable {
        case home, browse, favorites, search
        
        var id: String { rawValue }
        
        var title: String {
            switch self {
            case .home: return "Home"
            case .browse: return "Browse"
            case .favorites: return "Favorites"
            case .search: return "Search"
            }
        }
        
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .browse: return "square.grid.2x2.fill"
            case .favorites: return "heart.fill"
            case .search: return "magnifyingglass"
            }
        }
    }
    
    var body: some View {
        TabView(selection: $selection) {
            NavigationView {
                GridHomeView()
            }
            .tabItem {
                VStack {
                    Image(systemName: Tab.home.icon)
                    Text(Tab.home.title)
                }
            }
            .tag(Tab.home)
            
            NavigationView {
                EventListView()
            }
            .tabItem {
                VStack {
                    Image(systemName: Tab.browse.icon)
                    Text(Tab.browse.title)
                }
            }
            .tag(Tab.browse)
        }
        .onAppear {
            // Configure appearance
            setupAppearance()
        }
    }
    
    private func setupAppearance() {
        // Configure tab bar appearance
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = .systemBackground
        
        if #available(tvOS 15.0, *) {
            UITabBar.appearance().standardAppearance = tabBarAppearance
            UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
        } else {
            UITabBar.appearance().barTintColor = .systemBackground
        }
    }
}

// MARK: - Preview

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(EventStore.preview)
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
