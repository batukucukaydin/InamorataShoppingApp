import XCTest

final class InamorataUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-reset-state", "-hide-status-bar", "-skip-splash"]
        app.launch()
    }

    func testShoppingJourneyAndScreenshots() throws {
        // 1 — Giriş ekranı
        let guestButton = app.buttons["guestButton"]
        XCTAssertTrue(guestButton.waitForExistence(timeout: 20))
        capture("01-auth")

        guestButton.tap()

        // 2 — Ana sayfa
        XCTAssertTrue(app.staticTexts["Yeni Gelenler"].waitForExistence(timeout: 20))
        sleep(2)
        capture("02-home")

        // 2b — Editoryal koleksiyon
        let collectionCard = app.buttons["collection-winter-atelier"]
        scrollUntilVisible(collectionCard)

        if collectionCard.isHittable {
            collectionCard.tap()
        } else {
            app.staticTexts["Kış Atölyesi"].firstMatch.tap()
        }

        XCTAssertTrue(app.staticTexts["EDİTORYAL SEÇKİ"].waitForExistence(timeout: 10))
        sleep(2)
        capture("02b-collection")
        app.buttons["Geri"].firstMatch.tap()
        sleep(1)

        // 3 — Keşfet
        app.tabBars.buttons["Keşfet"].tap()

        let searchField = app.textFields["Ürün, kategori veya parça ara"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 10))
        searchField.tap()
        searchField.typeText("Aurora")
        searchField.typeText("\n")
        sleep(1)
        capture("03-search")

        // 3b — Filtreler
        let filterButton = app.buttons["filterButton"]
        XCTAssertTrue(filterButton.waitForExistence(timeout: 5))
        filterButton.tap()
        XCTAssertTrue(app.staticTexts["Filtreler"].waitForExistence(timeout: 5))
        sleep(1)
        capture("03b-filters")
        app.buttons["Kapat"].firstMatch.tap()
        sleep(1)

        // 4 — Ürün detayı
        app.tabBars.buttons["Atölye"].tap()

        let featured = app.buttons["featuredProduct"]
        XCTAssertTrue(featured.waitForExistence(timeout: 10))
        featured.tap()

        let addToCart = app.buttons["addToCartButton"]
        XCTAssertTrue(addToCart.waitForExistence(timeout: 10))
        sleep(2)
        capture("04-product")

        // 5 — AR vitrin
        let arButton = app.buttons["openARButton"]
        scrollUntilVisible(arButton)
        arButton.tap()

        XCTAssertTrue(app.staticTexts["Evinizde deneyin"].waitForExistence(timeout: 12))
        sleep(1)
        capture("05-ar")

        let closeAR = app.buttons["closeARButton"]
        XCTAssertTrue(closeAR.waitForExistence(timeout: 5))
        closeAR.tap()

        // 4b — Değerlendirmeler
        let writeReview = app.buttons["Yorum Yaz"]
        scrollUntilVisible(writeReview)
        sleep(1)
        capture("04b-reviews")

        // 6 — Sepet
        XCTAssertTrue(addToCart.waitForExistence(timeout: 10))
        addToCart.tap()
        sleep(3)

        let backButton = app.buttons["backButton"]
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        backButton.tap()
        sleep(1)

        app.tabBars.buttons["Sepet"].tap()

        let checkoutButton = app.buttons["goToCheckoutButton"]
        XCTAssertTrue(checkoutButton.waitForExistence(timeout: 10))
        sleep(1)
        capture("06-cart")

        // 6b — İndirim kodu
        let promoField = app.textFields["İndirim kodu"]
        scrollUntilVisible(promoField)
        promoField.tap()
        promoField.typeText("INAMORATA10")

        let applyPromo = app.buttons["promoApplyButton"]
        XCTAssertTrue(applyPromo.waitForExistence(timeout: 5))
        applyPromo.tap()
        sleep(3)
        capture("06b-cart-promo")

        checkoutButton.tap()

        // 7 — Ödeme formu
        let nameField = app.textFields["Adınız ve soyadınız"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        sleep(1)
        capture("07-checkout")

        fill("Batuhan Küçükaydın", into: app.textFields["Adınız ve soyadınız"])
        fill("05551112233", into: app.textFields["05xx xxx xx xx"])
        fill("İstanbul", into: app.textFields["İstanbul"])
        fill("Kadıköy", into: app.textFields["Kadıköy"])
        fill(
            "Moda Mahallesi, Bahariye Caddesi No 12 Daire 3",
            into: app.textFields["Mahalle, sokak, bina ve daire no"]
        )

        fill("4242424242424242", into: app.textFields["0000 0000 0000 0000"])
        fill("1229", into: app.textFields["AA/YY"])
        fill("123", into: app.textFields["123"])
        fill("BATUHAN KUCUKAYDIN", into: app.textFields["Kart sahibinin adı"])

        scrollUp()
        sleep(1)

        let submit = app.buttons["submitOrderButton"]
        scrollUntilVisible(submit)
        submit.tap()

        // 8 — Sipariş onayı
        XCTAssertTrue(app.staticTexts["SİPARİŞ ONAYLANDI"].waitForExistence(timeout: 20))
        sleep(1)
        capture("08-success")

        app.buttons["Alışverişe Devam Et"].tap()
        sleep(1)

        // 9 — Profil
        app.tabBars.buttons["Profil"].tap()
        XCTAssertTrue(app.staticTexts["Siparişlerim"].waitForExistence(timeout: 10))
        sleep(1)
        capture("09-profile")

        // 10 — Siparişler
        app.staticTexts["Siparişlerim"].tap()
        XCTAssertTrue(app.staticTexts["HAZIRLANIYOR"].waitForExistence(timeout: 10))
        sleep(2)
        capture("10-orders")

        // 11 — Sipariş detayı
        let orderCard = app.buttons["orderCard"].firstMatch

        if orderCard.waitForExistence(timeout: 5) {
            orderCard.tap()
        } else {
            app.staticTexts["Aurora Bomber"].firstMatch.tap()
        }

        XCTAssertTrue(app.staticTexts["SİPARİŞ DETAYI"].waitForExistence(timeout: 10))
        sleep(1)
        capture("11-order-detail")

        // 12 — Yeniden sipariş
        let reorderButton = app.buttons["reorderButton"]
        scrollUntilVisible(reorderButton)
        reorderButton.tap()

        XCTAssertTrue(app.buttons["goToCheckoutButton"].waitForExistence(timeout: 10))
    }

    // MARK: - Yardımcılar

    private func fill(_ text: String, into field: XCUIElement) {
        scrollUntilVisible(field)

        field.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        sleep(1)

        field.typeText(text)
        sleep(1)

        dismissKeyboard()
    }

    private func dismissKeyboard() {
        let done = app.buttons["dismissKeyboardButton"]

        if done.waitForExistence(timeout: 2), done.isHittable {
            done.tap()
            usleep(400_000)
        }
    }

    private func scrollUntilVisible(_ element: XCUIElement, maxSwipes: Int = 8) {
        var attempts = 0

        while !element.isHittable && attempts < maxSwipes {
            scrollUp()
            attempts += 1
        }

        XCTAssertTrue(element.isHittable, "Öğe görünür değil: \(element)")
    }

    /// Metin alanlarının ve alt çubuğun üzerinden geçmemek için sağ kenardan dikey kaydırma.
    private func scrollUp() {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.94, dy: 0.45))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.94, dy: 0.18))
        start.press(forDuration: 0.05, thenDragTo: end)
        usleep(350_000)
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
