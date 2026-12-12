import XCTest
@testable import Inamorata

final class ProductFilterTests: XCTestCase {
    private let products = DemoCatalogService().products

    func testPriceBandMatchesExpectedProducts() {
        var filter = ProductFilter()
        filter.priceBand = .under2k

        let results = products.filter { filter.matches($0) }

        XCTAssertTrue(results.contains { $0.id == "nuit-parfum" })
        XCTAssertFalse(results.contains { $0.id == "aurora-coat" })
        XCTAssertTrue(results.allSatisfy { $0.price < 2_000 })
    }

    func testOnlyNewFiltersOlderProducts() {
        var filter = ProductFilter()
        filter.onlyNew = true

        let results = products.filter { filter.matches($0) }

        XCTAssertFalse(results.isEmpty)
        XCTAssertTrue(results.allSatisfy(\.isNew))
    }

    func testSizeFilterMatchesAnySelectedSize() {
        var filter = ProductFilter()
        filter.sizes = ["M"]

        let results = products.filter { filter.matches($0) }

        XCTAssertTrue(results.contains { $0.id == "aurora-coat" })
        XCTAssertFalse(results.contains { $0.id == "meridian-watch" })
    }

    func testActiveCountAndClear() {
        var filter = ProductFilter()
        filter.priceBand = .premium
        filter.sizes = ["S"]
        filter.onlyNew = true

        XCTAssertEqual(filter.activeCount, 3)
        XCTAssertTrue(filter.isActive)

        filter.clear()

        XCTAssertEqual(filter.activeCount, 0)
        XCTAssertFalse(filter.isActive)
    }
}
