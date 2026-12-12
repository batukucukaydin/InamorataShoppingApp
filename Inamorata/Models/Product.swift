import Foundation

enum ProductCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case giyim
    case elektronik
    case ev
    case aksesuar

    var id: String { rawValue }

    var title: String {
        switch self {
        case .giyim: return "Giyim"
        case .elektronik: return "Elektronik"
        case .ev: return "Ev"
        case .aksesuar: return "Aksesuar"
        }
    }

    var symbol: String {
        switch self {
        case .giyim: return "tshirt"
        case .elektronik: return "headphones"
        case .ev: return "house"
        case .aksesuar: return "bag"
        }
    }
}

struct Product: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let subtitle: String
    let category: ProductCategory
    let price: Int
    let originalPrice: Int?
    let sizes: [String]
    let description: String
    let highlights: [String]
    let imageURLs: [String]
    let isNew: Bool
    let isFeatured: Bool

    var imageURL: URL? {
        imageURLs.first.flatMap { URL(string: $0) }
    }

    var galleryURLs: [URL] {
        imageURLs.compactMap { URL(string: $0) }
    }

    var hasSizeChoice: Bool {
        sizes.count > 1
    }

    var discountPercent: Int? {
        guard let originalPrice, originalPrice > price else { return nil }
        return Int(((Double(originalPrice - price) / Double(originalPrice)) * 100).rounded())
    }
}
