import Foundation

struct EditorialCollection: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let subtitle: String
    let note: String
    let imageURLs: [String]
    let productIDs: [String]

    var imageURL: URL? {
        imageURLs.first.flatMap { URL(string: $0) }
    }

    var galleryURLs: [URL] {
        imageURLs.compactMap { URL(string: $0) }
    }
}
