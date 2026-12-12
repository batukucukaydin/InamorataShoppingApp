import Foundation

@MainActor
@Observable
final class WishlistStore {
    private(set) var productIDs: [String] = []

    private let defaults: UserDefaults?

    init(defaults: UserDefaults? = .standard) {
        self.defaults = defaults

        if let defaults,
           let stored = Persistence.load([String].self, forKey: PersistenceKey.wishlist, defaults: defaults) {
            productIDs = stored
        }
    }

    var count: Int {
        productIDs.count
    }

    func contains(_ id: String) -> Bool {
        productIDs.contains(id)
    }

    func toggle(_ id: String) {
        if let index = productIDs.firstIndex(of: id) {
            productIDs.remove(at: index)
        } else {
            productIDs.insert(id, at: 0)
        }

        persist()
    }

    private func persist() {
        guard let defaults else { return }
        Persistence.save(productIDs, forKey: PersistenceKey.wishlist, defaults: defaults)
    }
}
