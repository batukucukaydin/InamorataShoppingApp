import SwiftUI

@main
struct InamorataApp: App {
    @State private var model: AppModel

    init() {
        if ProcessInfo.processInfo.arguments.contains("-reset-state") {
            let defaults = UserDefaults.standard
            [
                PersistenceKey.users,
                PersistenceKey.session,
                PersistenceKey.cart,
                PersistenceKey.promo,
                PersistenceKey.wishlist,
                PersistenceKey.orders,
                PersistenceKey.reviews,
                PersistenceKey.recentlyViewed
            ].forEach { defaults.removeObject(forKey: $0) }
        }

        _model = State(initialValue: AppModel())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .preferredColorScheme(.dark)
                .tint(Theme.champagne)
        }
    }
}
