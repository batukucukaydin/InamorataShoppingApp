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
    let discount: Int
    let shipping: Int
    let total: Int
    let address: ShippingAddress
    let cardLast4: String
    let promoCode: String?

    var itemCount: Int {
        lines.reduce(0) { $0 + $1.quantity }
    }

    func status(at referenceDate: Date = Date()) -> OrderStatus {
        let days = Calendar.current.dateComponents([.day], from: date, to: referenceDate).day ?? 0

        switch days {
        case 4...:
            return .delivered
        case 2...3:
            return .shipped
        default:
            return .preparing
        }
    }
}

enum OrderStatus: String, Codable, CaseIterable {
    case preparing
    case shipped
    case delivered

    var title: String {
        switch self {
        case .preparing: return "Hazırlanıyor"
        case .shipped: return "Kargoda"
        case .delivered: return "Teslim Edildi"
        }
    }

    var symbol: String {
        switch self {
        case .preparing: return "shippingbox"
        case .shipped: return "truck.box"
        case .delivered: return "checkmark.seal"
        }
    }

    var step: Int {
        switch self {
        case .preparing: return 0
        case .shipped: return 1
        case .delivered: return 2
        }
    }
}
