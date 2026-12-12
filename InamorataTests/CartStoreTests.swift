import XCTest
@testable import Inamorata

@MainActor
final class CartStoreTests: XCTestCase {
    private var cart: CartStore!
    private var catalog: [Product]!

    override func setUp() async throws {
        cart = CartStore(defaults: nil)
        catalog = DemoCatalogService().products
    }

    func testAddMergesSameProductAndSize() {
        let product = catalog.first { $0.hasSizeChoice }!
        let size = product.sizes[0]

        cart.add(product, size: size, quantity: 1)
        cart.add(product, size: size, quantity: 2)

        XCTAssertEqual(cart.lines.count, 1)
        XCTAssertEqual(cart.lines[0].quantity, 3)
        XCTAssertEqual(cart.itemCount, 3)
    }

    func testDifferentSizesCreateSeparateLines() {
        let product = catalog.first { $0.sizes.count >= 2 }!

        cart.add(product, size: product.sizes[0], quantity: 1)
        cart.add(product, size: product.sizes[1], quantity: 1)

        XCTAssertEqual(cart.lines.count, 2)
        XCTAssertEqual(cart.itemCount, 2)
    }

    func testShippingIsChargedBelowThreshold() {
        let product = catalog.first { $0.id == "nuit-parfum" }!
        cart.add(product, size: product.sizes.first, quantity: 1)

        XCTAssertLessThan(cart.subtotal, 2_500)
        XCTAssertEqual(cart.shipping, 79)
        XCTAssertEqual(cart.total, cart.subtotal + 79)
        XCTAssertEqual(cart.freeShippingRemaining, 2_500 - cart.subtotal)
    }

    func testShippingIsFreeAboveThreshold() {
        let product = catalog.first { $0.id == "aurora-coat" }!
        cart.add(product, size: product.sizes.first, quantity: 1)

        XCTAssertGreaterThanOrEqual(cart.subtotal, 2_500)
        XCTAssertEqual(cart.shipping, 0)
        XCTAssertEqual(cart.total, cart.subtotal)
    }

    func testDecrementToZeroRemovesLine() {
        let product = catalog[0]
        cart.add(product, size: product.sizes.first, quantity: 1)

        let line = cart.lines[0]
        cart.decrement(line)

        XCTAssertTrue(cart.lines.isEmpty)
        XCTAssertEqual(cart.itemCount, 0)
    }

    func testClearRemovesEverything() {
        let product = catalog[0]
        cart.add(product, size: product.sizes.first, quantity: 2)
        cart.clear()

        XCTAssertTrue(cart.lines.isEmpty)
        XCTAssertEqual(cart.subtotal, 0)
        XCTAssertEqual(cart.total, 0)
    }
}
