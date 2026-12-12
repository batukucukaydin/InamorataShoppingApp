import Foundation

struct UserProfile: Identifiable, Hashable, Codable {
    let id: String
    let name: String
    let email: String
    let joined: Date
    let isGuest: Bool

    var initials: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap(\.first)
        return String(letters).uppercasedTR
    }
}
