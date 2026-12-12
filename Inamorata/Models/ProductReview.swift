import Foundation

struct ProductReview: Identifiable, Hashable, Codable {
    let id: String
    let productID: String
    let author: String
    let rating: Int
    let comment: String
    let date: Date
}

struct ReviewSummary: Equatable {
    let average: Double
    let count: Int

    static let empty = ReviewSummary(average: 0, count: 0)
}
