import Foundation

@MainActor
@Observable
final class OrderStore {
    private(set) var orders: [Order] = []

    private let defaults: UserDefaults?

    init(defaults: UserDefaults? = .standard) {
        self.defaults = defaults

        if let defaults,
           let stored = Persistence.load([Order].self, forKey: PersistenceKey.orders, defaults: defaults) {
            orders = stored
        }
    }

    @discardableResult
    func place(
        lines: [CartLine],
        subtotal: Int,
        discount: Int,
        shipping: Int,
        address: ShippingAddress,
        cardLast4: String,
        promoCode: String?
    ) -> Order {
        let total = max(0, subtotal - discount) + shipping

        let order = Order(
            id: Self.makeOrderID(),
            date: Date(),
            lines: lines,
            subtotal: subtotal,
            discount: discount,
            shipping: shipping,
            total: total,
            address: address,
            cardLast4: cardLast4,
            promoCode: promoCode
        )

        orders.insert(order, at: 0)
        persist()
        return order
    }

    private func persist() {
        guard let defaults else { return }
        Persistence.save(orders, forKey: PersistenceKey.orders, defaults: defaults)
    }

    private static func makeOrderID() -> String {
        "INA-" + String(format: "%05d", Int.random(in: 10000...99999))
    }
}
