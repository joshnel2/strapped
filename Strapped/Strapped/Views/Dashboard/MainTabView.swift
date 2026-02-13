import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Explore")
                }
                .tag(0)

            RecordingView()
                .tabItem {
                    Image(systemName: "video.fill")
                    Text("Record")
                }
                .tag(1)

            EarningsView()
                .tabItem {
                    Image(systemName: "dollarsign.circle.fill")
                    Text("Earnings")
                }
                .tag(2)

            ProfileView()
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
                .tag(3)
        }
        .accentColor(.strappedGreen)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.backgroundColor = UIColor(Color.strappedBlack)
            appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.strappedGray)
            appearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(Color.strappedGray)]
            appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.strappedGreen)
            appearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.strappedGreen)]
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
