import Foundation

@MainActor
@Observable
final class CartStore {
    private(set) var lines: [CartLine] = []

    private let defaults: UserDefaults?
    private let freeShippingThreshold = 2_500
    private let shippingFee = 79

    init(defaults: UserDefaults? = .standard) {
        self.defaults = defaults

        if let defaults,
           let stored = Persistence.load([CartLine].self, forKey: PersistenceKey.cart, defaults: defaults) {
            lines = stored
        }
    }

    var itemCount: Int {
        lines.reduce(0) { $0 + $1.quantity }
    }

    var subtotal: Int {
        lines.reduce(0) { $0 + $1.totalPrice }
    }

    var shipping: Int {
        lines.isEmpty || subtotal >= freeShippingThreshold ? 0 : shippingFee
    }

    var total: Int {
        subtotal + shipping
    }

    var freeShippingRemaining: Int {
        max(0, freeShippingThreshold - subtotal)
    }

    var freeShippingProgress: Double {
        min(1, Double(subtotal) / Double(freeShippingThreshold))
    }

    func add(_ product: Product, size: String?, quantity: Int = 1) {
        let resolvedSize = product.hasSizeChoice ? size : product.sizes.first

        if let index = lines.firstIndex(where: { $0.product.id == product.id && $0.size == resolvedSize }) {
            lines[index].quantity += quantity
        } else {
            lines.append(CartLine(product: product, size: resolvedSize, quantity: quantity))
        }

        persist()
    }

    func increment(_ line: CartLine) {
        setQuantity(line.quantity + 1, for: line)
    }

    func decrement(_ line: CartLine) {
        setQuantity(line.quantity - 1, for: line)
    }

    func setQuantity(_ quantity: Int, for line: CartLine) {
        guard let index = lines.firstIndex(where: { $0.id == line.id }) else { return }

        if quantity <= 0 {
            lines.remove(at: index)
        } else {
            lines[index].quantity = quantity
        }

        persist()
    }

    func remove(_ line: CartLine) {
        lines.removeAll { $0.id == line.id }
        persist()
    }

    func clear() {
        lines.removeAll()
        persist()
    }

    private func persist() {
        guard let defaults else { return }
        Persistence.save(lines, forKey: PersistenceKey.cart, defaults: defaults)
    }
}
