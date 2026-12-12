import XCTest
@testable import Inamorata

@MainActor
final class AuthStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suiteName: String!

    override func setUp() async throws {
        suiteName = "inamorata.tests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() async throws {
        defaults.removePersistentDomain(forName: suiteName)
        defaults = nil
    }

    func testSignUpCreatesSession() throws {
        let store = AuthStore(defaults: defaults)

        try store.signUp(name: "Test Kullanıcı", email: "test@inamorata.app", password: "secret1")

        XCTAssertEqual(store.session?.name, "Test Kullanıcı")
        XCTAssertEqual(store.session?.email, "test@inamorata.app")
        XCTAssertEqual(store.session?.isGuest, false)
    }

    func testWrongPasswordThrows() throws {
        let store = AuthStore(defaults: defaults)
        try store.signUp(name: "Test Kullanıcı", email: "test@inamorata.app", password: "secret1")
        store.logout()

        XCTAssertThrowsError(try store.signIn(email: "test@inamorata.app", password: "wrong-password")) { error in
            XCTAssertEqual(error as? AuthError, .invalidCredentials)
        }
        XCTAssertNil(store.session)
    }

    func testSessionPersistsAcrossStoreInstances() throws {
        let first = AuthStore(defaults: defaults)
        try first.signUp(name: "Kalıcı Kullanıcı", email: "kalici@inamorata.app", password: "secret1")

        let second = AuthStore(defaults: defaults)
        XCTAssertEqual(second.session?.email, "kalici@inamorata.app")
    }

    func testDuplicateEmailRejected() throws {
        let store = AuthStore(defaults: defaults)
        try store.signUp(name: "Bir", email: "ayni@inamorata.app", password: "secret1")
        store.logout()

        XCTAssertThrowsError(try store.signUp(name: "İki", email: "ayni@inamorata.app", password: "secret2")) { error in
            XCTAssertEqual(error as? AuthError, .userExists)
        }
    }

    func testGuestSession() {
        let store = AuthStore(defaults: defaults)
        store.continueAsGuest()

        XCTAssertEqual(store.session?.isGuest, true)
        XCTAssertEqual(store.session?.initials, "M")
    }
}
