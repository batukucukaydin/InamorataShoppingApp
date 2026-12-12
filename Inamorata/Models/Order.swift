import Foundation

struct ShippingAddress: Hashable, Codable {
    var fullName: String
    var phone: String
    var city: String
    var district: String
    var addressLine: String
    var note: String = ""

    var oneLine: String {
        "\(addressLine), \(district) / \(city)"
    }
}

struct Order: Identifiable, Hashable, Codable {
    let id: String
    let date: Date
    let lines: [CartLine]
    let subtotal: Int
    let shipping: Int
    let total: Int
    let address: ShippingAddress
    let cardLast4: String

    var itemCount: Int {
        lines.reduce(0) { $0 + $1.quantity }
    }
}
