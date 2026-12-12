import Foundation
import Observation
import SwiftUI

enum AppTab: Hashable {
    case home
    case search
    case cart
    case profile
}

struct ToastMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let symbol: String
}

@MainActor
@Observable
final class AppModel {
    var products: [Product]
    let auth: AuthStore
    let cart: CartStore
    let wishlist: WishlistStore
    let orders: OrderStore

    var selectedTab: AppTab = .home
    var toast: ToastMessage?

    private var toastTask: Task<Void, Never>?

    init(catalog: any CatalogService = DemoCatalogService()) {
        products = catalog.products
        auth = AuthStore()
        cart = CartStore()
        wishlist = WishlistStore()
        orders = OrderStore()
    }

    // MARK: - Katalog

    var featuredProduct: Product {
        products.first(where: \.isFeatured) ?? products[0]
    }

    var newArrivals: [Product] {
        products.filter(\.isNew)
    }

    func product(withID id: String) -> Product? {
        products.first { $0.id == id }
    }

    func wishlistedProducts() -> [Product] {
        wishlist.productIDs.compactMap(product(withID:))
    }

    // MARK: - Aksiyonlar

    func addToCart(_ product: Product, size: String?, quantity: Int) {
        cart.add(product, size: size, quantity: quantity)
        showToast("\(product.name) sepete eklendi", symbol: "bag.fill")
    }

    func toggleWishlist(_ product: Product) {
        wishlist.toggle(product.id)
        let added = wishlist.contains(product.id)
        showToast(
            added ? "\(product.name) favorilere eklendi" : "\(product.name) favorilerden çıkarıldı",
            symbol: added ? "heart.fill" : "heart.slash"
        )
    }

    func completeCheckout(address: ShippingAddress, cardLast4: String) -> Order {
        let order = orders.place(
            lines: cart.lines,
            subtotal: cart.subtotal,
            shipping: cart.shipping,
            address: address,
            cardLast4: cardLast4
        )
        cart.clear()
        return order
    }

    // MARK: - Toast

    func showToast(_ text: String, symbol: String = "checkmark.circle.fill") {
        toastTask?.cancel()

        withAnimation(.spring(response: 0.4, dampingFraction: 0.82)) {
            toast = ToastMessage(text: text, symbol: symbol)
        }

        toastTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(2.2))
            guard !Task.isCancelled else { return }

            withAnimation(.easeInOut(duration: 0.25)) {
                self?.toast = nil
            }
        }
    }
}
