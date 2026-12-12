import XCTest
@testable import Inamorata

@MainActor
final class ReviewStoreTests: XCTestCase {
    func testSeedReviewSummary() {
        let store = ReviewStore(defaults: nil)
        let summary = store.summary(for: "aurora-coat")

        XCTAssertEqual(summary.count, 2)
        XCTAssertEqual(summary.average, 4.5, accuracy: 0.001)
    }

    func testAddingReviewUpdatesSummaryAndOrder() {
        let store = ReviewStore(defaults: nil)

        store.addReview(
            productID: "aurora-coat",
            author: "Test Kullanıcı",
            rating: 5,
            comment: "Çok beğendim, kumaşı harika."
        )

        let summary = store.summary(for: "aurora-coat")
        let reviews = store.reviews(for: "aurora-coat")

        XCTAssertEqual(summary.count, 3)
        XCTAssertEqual(summary.average, (5 + 4 + 5) / 3.0, accuracy: 0.001)
        XCTAssertEqual(reviews.first?.author, "Test Kullanıcı")
    }

    func testEmptyCommentIsIgnored() {
        let store = ReviewStore(defaults: nil)

        store.addReview(productID: "aurora-coat", author: "Test", rating: 4, comment: "   ")

        XCTAssertEqual(store.summary(for: "aurora-coat").count, 2)
    }

    func testReviewPersistsAcrossStoreInstances() {
        let suiteName = "inamorata.tests.reviews.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let first = ReviewStore(defaults: defaults)
        first.addReview(
            productID: "meridian-watch",
            author: "Kalıcı Kullanıcı",
            rating: 5,
            comment: "Kadranı çok şık, kordon kaliteli."
        )

        let second = ReviewStore(defaults: defaults)
        XCTAssertEqual(second.summary(for: "meridian-watch").count, 3)
    }
}
