import XCTest
@testable import Inamorata

@MainActor
final class OrderTests: XCTestCase {
    private let product = DemoCatalogService().products[0]

    private func makeOrder(daysAgo: Int, discount: Int = 0, shipping: Int = 0) -> Order {
        let line = CartLine(product: product, size: product.sizes.first, quantity: 1)
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date()) ?? Date()

        return Order(
            id: "INA-00001",
            date: date,
            lines: [line],
            subtotal: product.price,
            discount: discount,
            shipping: shipping,
            total: product.price - discount + shipping,
            address: ShippingAddress(
                fullName: "Batuhan Küçükaydın",
                phone: "05551112233",
                city: "İstanbul",
                district: "Kadıköy",
                addressLine: "Moda Mahallesi No 12"
            ),
            cardLast4: "4242",
            promoCode: discount > 0 ? "INAMORATA10" : nil
        )
    }

    func testOrderStatusProgressesWithTime() {
        XCTAssertEqual(makeOrder(daysAgo: 0).status(), .preparing)
        XCTAssertEqual(makeOrder(daysAgo: 1).status(), .preparing)
        XCTAssertEqual(makeOrder(daysAgo: 2).status(), .shipped)
        XCTAssertEqual(makeOrder(daysAgo: 3).status(), .shipped)
        XCTAssertEqual(makeOrder(daysAgo: 4).status(), .delivered)
        XCTAssertEqual(makeOrder(daysAgo: 10).status(), .delivered)
    }

    func testOrderStoreCreatesDiscountedOrder() {
        let store = OrderStore(defaults: nil)
        let line = CartLine(product: product, size: product.sizes.first, quantity: 1)

        let order = store.place(
            lines: [line],
            subtotal: 8_750,
            discount: 875,
            shipping: 0,
            address: ShippingAddress(
                fullName: "Batuhan Küçükaydın",
                phone: "05551112233",
                city: "İstanbul",
                district: "Kadıköy",
                addressLine: "Moda Mahallesi No 12"
            ),
            cardLast4: "4242",
            promoCode: "INAMORATA10"
        )

        XCTAssertEqual(store.orders.count, 1)
        XCTAssertEqual(order.discount, 875)
        XCTAssertEqual(order.total, 7_875)
        XCTAssertEqual(order.promoCode, "INAMORATA10")
    }
}
