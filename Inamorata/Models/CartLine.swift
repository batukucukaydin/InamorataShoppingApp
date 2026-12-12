import Foundation

struct CartLine: Identifiable, Hashable, Codable {
    let product: Product
    let size: String?
    var quantity: Int

    var id: String {
        product.id + "-" + (size ?? "standart")
    }

    var totalPrice: Int {
        product.price * quantity
    }
}
