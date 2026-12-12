import Foundation

/// Katalog kaynağı. Firebase / Firestore'a geçişte bu protokolün
/// yeni bir uygulaması yazılıp AppModel'e enjekte edilir.
protocol CatalogService {
    var products: [Product] { get }
    var collections: [EditorialCollection] { get }
}

struct DemoCatalogService: CatalogService {
    var products: [Product] { CatalogData.products }
    var collections: [EditorialCollection] { CatalogData.collections }
}
