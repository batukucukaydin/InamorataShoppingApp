import Foundation

enum PriceBand: String, CaseIterable, Identifiable {
    case under2k
    case mid
    case premium
    case luxe

    var id: String { rawValue }

    var title: String {
        switch self {
        case .under2k: return "₺2.000'ye kadar"
        case .mid: return "₺2.000 – ₺5.000"
        case .premium: return "₺5.000 – ₺10.000"
        case .luxe: return "₺10.000+"
        }
    }

    var range: ClosedRange<Int> {
        switch self {
        case .under2k: return 0...1_999
        case .mid: return 2_000...4_999
        case .premium: return 5_000...9_999
        case .luxe: return 10_000...Int.max
        }
    }

    func contains(_ price: Int) -> Bool {
        range.contains(price)
    }
}

struct ProductFilter: Equatable {
    var priceBand: PriceBand?
    var sizes: Set<String> = []
    var onlyNew = false

    var isActive: Bool {
        activeCount > 0
    }

    var activeCount: Int {
        var count = 0
        if priceBand != nil { count += 1 }
        if !sizes.isEmpty { count += 1 }
        if onlyNew { count += 1 }
        return count
    }

    func matches(_ product: Product) -> Bool {
        if onlyNew, !product.isNew {
            return false
        }

        if let priceBand, !priceBand.contains(product.price) {
            return false
        }

        if !sizes.isEmpty {
            let normalizedSelection = Set(sizes.map { $0.lowercased() })
            let matchesSize = product.sizes.contains { normalizedSelection.contains($0.lowercased()) }
            if !matchesSize {
                return false
            }
        }

        return true
    }

    mutating func clear() {
        self = ProductFilter()
    }
}
