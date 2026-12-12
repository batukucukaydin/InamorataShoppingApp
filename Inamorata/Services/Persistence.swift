import Foundation

enum PersistenceKey {
    static let users = "inamorata.users.v2"
    static let session = "inamorata.session.v2"
    static let cart = "inamorata.cart.v2"
    static let promo = "inamorata.promo.v3"
    static let wishlist = "inamorata.wishlist.v2"
    static let orders = "inamorata.orders.v2"
    static let reviews = "inamorata.reviews.v3"
    static let recentlyViewed = "inamorata.recentlyViewed.v3"
}

enum Persistence {
    static func save<T: Encodable>(_ value: T, forKey key: String, defaults: UserDefaults = .standard) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }

    static func load<T: Decodable>(_ type: T.Type, forKey key: String, defaults: UserDefaults = .standard) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    static func remove(forKey key: String, defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key)
    }
}
