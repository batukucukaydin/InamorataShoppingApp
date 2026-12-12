import Foundation

@MainActor
@Observable
final class CartStore {
    private(set) var lines: [CartLine] = []
    private(set) var promoCode: String?

    static let samplePromoCode = "INAMORATA10"

    private static let promoCodes: [String: Double] = [
        "INAMORATA10": 0.10,
        "ATELIER20": 0.20
    ]

    private let defaults: UserDefaults?
    private let freeShippingThreshold = 2_500
    private let shippingFee = 79

    init(defaults: UserDefaults? = .standard) {
        self.defaults = defaults

        if let defaults,
           let stored = Persistence.load([CartLine].self, forKey: PersistenceKey.cart, defaults: defaults) {
            lines = stored
            promoCode = defaults.string(forKey: PersistenceKey.promo)
        }

        if lines.isEmpty {
            promoCode = nil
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

    var promoRate: Double {
        guard let promoCode else { return 0 }
        return Self.promoCodes[promoCode] ?? 0
    }

    var discount: Int {
        guard subtotal > 0, promoRate > 0 else { return 0 }
        return min(subtotal, Int((Double(subtotal) * promoRate).rounded()))
    }

    var total: Int {
        max(0, subtotal - discount) + shipping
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

        if lines.isEmpty {
            promoCode = nil
        }

        persist()
    }

    func remove(_ line: CartLine) {
        lines.removeAll { $0.id == line.id }

        if lines.isEmpty {
            promoCode = nil
        }

        persist()
    }

    func clear() {
        lines.removeAll()
        promoCode = nil
        persist()
    }

    @discardableResult
    func applyPromo(_ rawCode: String) -> Bool {
        let code = rawCode
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()

        guard !lines.isEmpty, Self.promoCodes[code] != nil else {
            return false
        }

        promoCode = code
        persist()
        return true
    }

    func clearPromo() {
        promoCode = nil
        persist()
    }

    private func persist() {
        guard let defaults else { return }

        Persistence.save(lines, forKey: PersistenceKey.cart, defaults: defaults)

        if let promoCode {
            defaults.set(promoCode, forKey: PersistenceKey.promo)
        } else {
            defaults.removeObject(forKey: PersistenceKey.promo)
        }
    }
}
