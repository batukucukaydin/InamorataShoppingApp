import Foundation
import CryptoKit

enum AuthError: LocalizedError {
    case missingName
    case invalidEmail
    case weakPassword
    case userExists
    case invalidCredentials

    var errorDescription: String? {
        switch self {
        case .missingName:
            return "Lütfen adınızı ve soyadınızı girin."
        case .invalidEmail:
            return "Geçerli bir e-posta adresi girin."
        case .weakPassword:
            return "Şifreniz en az 6 karakter olmalı."
        case .userExists:
            return "Bu e-posta ile bir hesap zaten var. Giriş yapmayı deneyin."
        case .invalidCredentials:
            return "E-posta veya şifre hatalı."
        }
    }
}

struct StoredUser: Codable {
    let id: String
    let name: String
    let email: String
    let joined: Date
    let passwordHash: String
    let salt: String
}

/// Demo kimlik doğrulama katmanı.
/// Firebase Auth'a geçmek için bu sınıfın yerine aynı arayüzü uygulayan bir servis koymak yeterli.
@MainActor
@Observable
final class AuthStore {
    private(set) var session: UserProfile?

    private var users: [String: StoredUser] = [:]
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults

        if let storedUsers = Persistence.load([String: StoredUser].self, forKey: PersistenceKey.users, defaults: defaults) {
            users = storedUsers
        }
        if let storedSession = Persistence.load(UserProfile.self, forKey: PersistenceKey.session, defaults: defaults) {
            session = storedSession
        }
    }

    func signIn(email: String, password: String) throws {
        let key = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let stored = users[key],
              stored.passwordHash == hash(password, salt: stored.salt) else {
            throw AuthError.invalidCredentials
        }

        persist(
            session: UserProfile(
                id: stored.id,
                name: stored.name,
                email: stored.email,
                joined: stored.joined,
                isGuest: false
            )
        )
    }

    func signUp(name: String, email: String, password: String) throws {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard cleanName.count >= 2 else { throw AuthError.missingName }
        guard cleanEmail.count >= 5, cleanEmail.contains("@"), cleanEmail.contains(".") else {
            throw AuthError.invalidEmail
        }
        guard password.count >= 6 else { throw AuthError.weakPassword }
        guard users[cleanEmail] == nil else { throw AuthError.userExists }

        let salt = UUID().uuidString
        let stored = StoredUser(
            id: UUID().uuidString,
            name: cleanName,
            email: cleanEmail,
            joined: Date(),
            passwordHash: hash(password, salt: salt),
            salt: salt
        )
        users[cleanEmail] = stored
        Persistence.save(users, forKey: PersistenceKey.users, defaults: defaults)

        persist(
            session: UserProfile(
                id: stored.id,
                name: stored.name,
                email: stored.email,
                joined: stored.joined,
                isGuest: false
            )
        )
    }

    func continueAsGuest() {
        persist(
            session: UserProfile(
                id: "guest",
                name: "Misafir",
                email: "misafir@inamorata.app",
                joined: Date(),
                isGuest: true
            )
        )
    }

    func logout() {
        session = nil
        Persistence.remove(forKey: PersistenceKey.session, defaults: defaults)
    }

    private func persist(session profile: UserProfile) {
        session = profile
        Persistence.save(profile, forKey: PersistenceKey.session, defaults: defaults)
    }

    private func hash(_ password: String, salt: String) -> String {
        let digest = SHA256.hash(data: Data((salt + password).utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
