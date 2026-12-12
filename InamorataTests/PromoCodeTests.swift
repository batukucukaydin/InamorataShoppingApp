import XCTest
@testable import Inamorata

@MainActor
final class PromoCodeTests: XCTestCase {
    private var cart: CartStore!
    private var product: Product!

    override func setUp() async throws {
        cart = CartStore(defaults: nil)
        product = DemoCatalogService().products.first { $0.id == "aurora-coat" }!
        cart.add(product, size: product.sizes.first, quantity: 1)
    }

    func testValidPromoAppliesDiscount() {
        XCTAssertTrue(cart.applyPromo("inamorata10"))

        XCTAssertEqual(cart.promoCode, "INAMORATA10")
        XCTAssertEqual(cart.discount, 875)
        XCTAssertEqual(cart.total, 7_875)
        XCTAssertEqual(cart.promoRate, 0.10, accuracy: 0.0001)
    }

    func testSecondPromoReplacesFirst() {
        XCTAssertTrue(cart.applyPromo("INAMORATA10"))
        XCTAssertTrue(cart.applyPromo("ATELIER20"))

        XCTAssertEqual(cart.promoCode, "ATELIER20")
        XCTAssertEqual(cart.discount, 1_750)
        XCTAssertEqual(cart.total, 7_000)
    }

    func testInvalidPromoRejected() {
        XCTAssertFalse(cart.applyPromo("YOKBOYLEBIRKOD"))

        XCTAssertNil(cart.promoCode)
        XCTAssertEqual(cart.discount, 0)
        XCTAssertEqual(cart.total, 8_750)
    }

    func testClearPromoRestoresTotal() {
        XCTAssertTrue(cart.applyPromo("INAMORATA10"))
        cart.clearPromo()

        XCTAssertNil(cart.promoCode)
        XCTAssertEqual(cart.total, 8_750)
    }

    func testClearingCartClearsPromo() {
        XCTAssertTrue(cart.applyPromo("INAMORATA10"))
        cart.clear()

        XCTAssertNil(cart.promoCode)
        XCTAssertEqual(cart.total, 0)
    }

    func testPromoPersistsAcrossCartInstances() {
        let suiteName = "inamorata.tests.promo.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let first = CartStore(defaults: defaults)
        first.add(product, size: product.sizes.first, quantity: 1)
        XCTAssertTrue(first.applyPromo("INAMORATA10"))

        let second = CartStore(defaults: defaults)
        XCTAssertEqual(second.promoCode, "INAMORATA10")
        XCTAssertEqual(second.discount, 875)
    }
}
