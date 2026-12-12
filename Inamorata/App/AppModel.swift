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
    var collections: [EditorialCollection]

    let auth: AuthStore
    let cart: CartStore
    let wishlist: WishlistStore
    let orders: OrderStore
    let reviews: ReviewStore
    let recentlyViewed: RecentlyViewedStore

    var selectedTab: AppTab = .home
    var toast: ToastMessage?

    private var toastTask: Task<Void, Never>?

    init(catalog: any CatalogService = DemoCatalogService()) {
        products = catalog.products
        collections = catalog.collections
        auth = AuthStore()
        cart = CartStore()
        wishlist = WishlistStore()
        orders = OrderStore()
        reviews = ReviewStore()
        recentlyViewed = RecentlyViewedStore()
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

    func products(in collection: EditorialCollection) -> [Product] {
        collection.productIDs.compactMap(product(withID:))
    }

    func wishlistedProducts() -> [Product] {
        wishlist.productIDs.compactMap(product(withID:))
    }

    var recentlyViewedProducts: [Product] {
        recentlyViewed.productIDs.compactMap(product(withID:))
    }

    func markViewed(_ product: Product) {
        recentlyViewed.mark(product.id)
    }

    func ratingSummary(for product: Product) -> ReviewSummary {
        reviews.summary(for: product.id)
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

    func reorder(_ order: Order) {
        for line in order.lines {
            cart.add(line.product, size: line.size, quantity: line.quantity)
        }

        showToast("\(order.itemCount) parça sepete eklendi", symbol: "arrow.clockwise")
        selectedTab = .cart
    }

    func completeCheckout(address: ShippingAddress, cardLast4: String) -> Order {
        let order = orders.place(
            lines: cart.lines,
            subtotal: cart.subtotal,
            discount: cart.discount,
            shipping: cart.shipping,
            address: address,
            cardLast4: cardLast4,
            promoCode: cart.promoCode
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
