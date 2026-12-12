import Foundation
import Observation

@MainActor
@Observable
final class RecentlyViewedStore {
    private(set) var productIDs: [String] = []

    private let defaults: UserDefaults?
    private let limit = 8

    init(defaults: UserDefaults? = .standard) {
        self.defaults = defaults

        if let defaults,
           let stored = Persistence.load([String].self, forKey: PersistenceKey.recentlyViewed, defaults: defaults) {
            productIDs = stored
        }
    }

    func mark(_ productID: String) {
        productIDs.removeAll { $0 == productID }
        productIDs.insert(productID, at: 0)

        if productIDs.count > limit {
            productIDs = Array(productIDs.prefix(limit))
        }

        persist()
    }

    func clear() {
        productIDs.removeAll()
        persist()
    }

    private func persist() {
        guard let defaults else { return }
        Persistence.save(productIDs, forKey: PersistenceKey.recentlyViewed, defaults: defaults)
    }
}
