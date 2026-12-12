import SwiftUI

struct MainTabView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        @Bindable var model = app

        ZStack {
            Theme.background.ignoresSafeArea()

            TabView(selection: $model.selectedTab) {
                HomeView()
                    .inamorataTabBar()
                    .tabItem {
                        Label("Atölye", systemImage: "sparkles")
                    }
                    .tag(AppTab.home)

                SearchView()
                    .inamorataTabBar()
                    .tabItem {
                        Label("Keşfet", systemImage: "magnifyingglass")
                    }
                    .tag(AppTab.search)

                CartView()
                    .inamorataTabBar()
                    .tabItem {
                        Label("Sepet", systemImage: "bag")
                    }
                    .tag(AppTab.cart)
                    .badge(app.cart.itemCount)

                ProfileView()
                    .inamorataTabBar()
                    .tabItem {
                        Label("Profil", systemImage: "person")
                    }
                    .tag(AppTab.profile)
            }
            .tint(Theme.champagne)
        }
    }
}

extension View {
    func inamorataTabBar() -> some View {
        self
            .toolbarBackground(Theme.background.opacity(0.94), for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
            .toolbarColorScheme(.dark, for: .tabBar)
    }
}
