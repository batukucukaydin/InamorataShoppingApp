import Foundation
import Observation

@MainActor
@Observable
final class ReviewStore {
    private(set) var userReviews: [ProductReview] = []

    private let defaults: UserDefaults?

    init(defaults: UserDefaults? = .standard) {
        self.defaults = defaults

        if let defaults,
           let stored = Persistence.load([ProductReview].self, forKey: PersistenceKey.reviews, defaults: defaults) {
            userReviews = stored
        }
    }

    func reviews(for productID: String) -> [ProductReview] {
        let seeds = ReviewSeeds.reviews[productID] ?? []
        let users = userReviews.filter { $0.productID == productID }

        return (seeds + users).sorted { $0.date > $1.date }
    }

    func summary(for productID: String) -> ReviewSummary {
        let all = reviews(for: productID)

        guard !all.isEmpty else {
            return .empty
        }

        let average = Double(all.reduce(0) { $0 + $1.rating }) / Double(all.count)
        return ReviewSummary(average: average, count: all.count)
    }

    func addReview(productID: String, author: String, rating: Int, comment: String) {
        let cleanComment = comment.trimmingCharacters(in: .whitespacesAndNewlines)

        guard rating >= 1, rating <= 5, !cleanComment.isEmpty else {
            return
        }

        let review = ProductReview(
            id: UUID().uuidString,
            productID: productID,
            author: author,
            rating: rating,
            comment: cleanComment,
            date: Date()
        )

        userReviews.insert(review, at: 0)
        persist()
    }

    private func persist() {
        guard let defaults else { return }
        Persistence.save(userReviews, forKey: PersistenceKey.reviews, defaults: defaults)
    }
}
