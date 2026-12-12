import XCTest
@testable import Inamorata

@MainActor
final class RecentlyViewedStoreTests: XCTestCase {
    func testMostRecentComesFirstWithoutDuplicates() {
        let store = RecentlyViewedStore(defaults: nil)

        store.mark("a")
        store.mark("b")
        store.mark("c")
        store.mark("a")

        XCTAssertEqual(store.productIDs, ["a", "c", "b"])
    }

    func testLimitIsEight() {
        let store = RecentlyViewedStore(defaults: nil)

        for index in 0..<12 {
            store.mark("product-\(index)")
        }

        XCTAssertEqual(store.productIDs.count, 8)
        XCTAssertEqual(store.productIDs.first, "product-11")
    }

    func testPersistence() {
        let suiteName = "inamorata.tests.recent.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let first = RecentlyViewedStore(defaults: defaults)
        first.mark("aurora-coat")

        let second = RecentlyViewedStore(defaults: defaults)
        XCTAssertEqual(second.productIDs, ["aurora-coat"])
    }
}
