<p align="center">
  <img src="Inamorata/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="104" alt="Inamorata uygulama ikonu" />
</p>

<h1 align="center">INAMORATA</h1>

<p align="center">
  Karanlıkta parlayan bir gardırop.<br/>
  Küratörlü bir butik deneyimi, artırılmış gerçeklikle.
</p>

> Inamorata, 2024 bitirme projesinin sıfırdan yeniden yazılmış 3. sürümü.
> Koyu editoryal bir görsel dil, çalışan bir alışveriş akışı, değerlendirmeler,
> indirim kodları, sipariş takibi ve SceneKit tabanlı bir AR vitrini içeriyor.

---

## Ekranlar

| Atölye | Editoryal Koleksiyon | Ürün | Değerlendirmeler |
| --- | --- | --- | --- |
| ![](docs/screenshots/home.jpg) | ![](docs/screenshots/collection.jpg) | ![](docs/screenshots/product.jpg) | ![](docs/screenshots/reviews.jpg) |

| Keşfet | Filtreler | Sepet | İndirim Kodu |
| --- | --- | --- | --- |
| ![](docs/screenshots/search.jpg) | ![](docs/screenshots/filters.jpg) | ![](docs/screenshots/cart.jpg) | ![](docs/screenshots/cart-promo.jpg) |

| Ödeme | Sipariş Onayı | Siparişler | Sipariş Detayı |
| --- | --- | --- | --- |
| ![](docs/screenshots/checkout.jpg) | ![](docs/screenshots/success.jpg) | ![](docs/screenshots/orders.jpg) | ![](docs/screenshots/order-detail.jpg) |

| Giriş | AR Vitrin | Profil | Açılış |
| --- | --- | --- | --- |
| ![](docs/screenshots/auth.jpg) | ![](docs/screenshots/ar.jpg) | ![](docs/screenshots/profile.jpg) | ![](docs/screenshots/splash.jpg) |

> Ekran görüntüleri iPhone 17 Pro simülatöründe alınmıştır.

---

## Özellikler

### Marka & deneyim
- Koddan çizilen **quatrefoil marka işareti**, serif/tracked **INAMORATA** wordmark'ı ve
  yeniden üretilebilir script ile üretilmiş yeni uygulama ikonu.
- Statik launch markı + animasyonlu **açılış ekranı** (mark, wordmark, çizgi animasyonu).
- Koyu editoryal tasarım sistemi: obsidyen zemin, fildişi/şampanya vurgular, geniş harf
  aralıklı etiketler, damask doku, iskelet yükleme, haptik geri bildirim.

### Katalog & keşif
- 12 küratörlü ürün; 3 **editoryal koleksiyon** (Kış Atölyesi, Gece Yarısı, Sakin Ev).
- Kategori filtreleri, canlı arama, sıralama ve **detaylı filtre sayfası**
  (fiyat aralığı, beden, sadece yeni gelenler).
- **Son baktıklarınız** ve ürün detayında **ilgili parçalar**.

### Ürün deneyimi
- Sinematik galeri, beden seçimi, adet, sabit satın alma çubuğu.
- **Puanlama ve yorumlar**: yıldız özeti, yorum listesi, yorum yazma sayfası.
- **Beden rehberi** (giyim/ayakkabı/tek beden), paylaşım, favoriler.
- **AR vitrin**: ürünü zemine yerleştirme, sürükle-döndür, pinch-ölçeklendirme;
  simülatörde zarif önizleme, cihazda kamera deneyimi.

### Sepet & ödeme
- Kalıcı sepet, beden bazlı birleştirme, ücretsiz kargo eşiği ve ilerleme çubuğu.
- **İndirim kodları**: `INAMORATA10` (%10), `ATELIER20` (%20) — kalıcı, doğrulanmış,
  siparişe işlenen indirim.
- Uçtan uca demo checkout: adres + kart doğrulama, ödeme simülasyonu, sipariş onayı.
- Klavye açıkken gizlenen alt çubuk ve "Bitti" klavye çubuğu.

### Sipariş sonrası
- Sipariş geçmişi, **durum zaman çizelgesi** (Hazırlanıyor → Kargoda → Teslim Edildi),
  adres/ödeme özeti ve **yeniden sipariş**.

### Teknik
- iOS 17+ SwiftUI, `@Observable` + environment enjeksiyonu, protokol tabanlı servisler.
- **Actor tabanlı görsel boru hattı**: bellek içi önbellek, eşzamanlı istek tekilleştirme,
  boyut küçültme, URLCache.
- `UserDefaults` üzerinde Codable kalıcılık; oturum, sepet, favoriler, siparişler,
  yorumlar, indirim kodu ve son görüntülenenler.
- **Gizlilik manifesti** (`PrivacyInfo.xcprivacy`), kamera izni, GitHub Actions CI.
- XcodeGen ile sürüm kontrolüne uygun proje; sıfır üçüncü parti bağımlılık.

---

## Gereksinimler

- Xcode 16 veya üzeri (Xcode 27 ile doğrulandı)
- iOS 17.0+ hedefi
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

`.xcodeproj` repoda hazır. Şema veya dosya yapısını değiştirirseniz:

```bash
xcodegen generate
open Inamorata.xcodeproj
```

`Inamorata` şemasını seçip bir iPhone simülatöründe çalıştırın. Gerçek cihaz için
Signing & Capabilities bölümünden takımınızı seçin.

### Demo kullanım

- **Üye Ol** ile herhangi bir e-posta ve en az 6 karakterlik şifreyle hesap oluşturun.
- Ya da **Misafir olarak devam et** seçeneğini kullanın.
- Sepette `INAMORATA10` kodunu deneyerek %10 indirimi görebilirsiniz.
- Tüm veriler cihazda (UserDefaults) tutulur; uygulamayı silmek verileri sıfırlar.

### AR notu

AR simülatörde desteklenmez; uygulama otomatik olarak önizleme moduna geçer.
Gerçek cihazda ilk açılışta kamera izni istenir.

---

## Mimari

```
Inamorata/
├── App/                  # Giriş, kök yönlendirme, AppModel, sekmeler
├── DesignSystem/         # Tema, marka, bileşenler, alanlar, görsel boru hattı
├── Models/               # Product, Collection, Review, Filter, CartLine, Order, User
├── Services/             # Auth, Cart, Wishlist, Orders, Reviews, RecentlyViewed, Catalog
├── Features/
│   ├── Auth/             # Giriş / kayıt / misafir
│   ├── Home/             # Vitrin, koleksiyonlar, yeni gelenler, son bakılanlar
│   ├── Search/           # Arama, sıralama, filtre sayfası
│   ├── Product/          # Galeri, beden, yorumlar, beden rehberi, AR, ilgili ürünler
│   ├── Cart/             # Sepet, indirim kodu, kargo eşiği, özet
│   ├── Checkout/         # Adres + kart doğrulama, demo ödeme, başarı ekranı
│   ├── Profile/          # Profil, siparişler, sipariş takibi, favoriler, hesap
│   └── AR/               # SceneKit vitrin, jestler, simülatör önizlemesi
└── Resources/            # Varlık kataloğu, marka assets, gizlilik manifesti
```

- **Durum yönetimi:** `@Observable` sınıflar + environment.
- **Servisler:** protokol tabanlı `CatalogService`; Firebase'e geçiş için hazır.
- **Görseller:** `ImageLoader` actor'ü; NSCache + URLCache + in-flight dedupe.
- **Testler:** 30 birim testi + 1 uçtan uca UI testi.

### Firebase'e geçiş

`CatalogService` ve `AuthStore` arayüzleri, Firestore/Firebase Auth adaptörleri için
hazır. Ayrıntılı adımlar: [`docs/ROADMAP.md`](docs/ROADMAP.md).

---

## Testler

```bash
xcodebuild test \
  -project Inamorata.xcodeproj \
  -scheme Inamorata \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

- **Birim testleri:** auth, sepet, indirim kodu, filtreler, yorumlar, son görüntülenenler,
  sipariş durumu ve sipariş oluşturma.
- **UI testi:** giriş → koleksiyon → arama → filtre → ürün → yorumlar → AR → sepet →
  indirim → ödeme → sipariş → sipariş detayı → yeniden sipariş.

Marka varlıklarını yeniden üretmek için:

```bash
swift scripts/generate-brand-assets.swift
```

---

## Sürüm geçmişi

- **v3.0 (2026)** — yeni marka kimliği ve açılış ekranı, editoryal koleksiyonlar, yorumlar,
  filtreler, indirim kodları, sipariş takibi/yeniden sipariş, görsel boru hattı, CI.
- **v2.0 (2026)** — sıfırdan SwiftUI yeniden yazımı; koyu tasarım sistemi, çalışan
  auth/sepet/ödeme akışları, AR vitrin, testler.
- **v1.0 (2024)** — ilk bitirme projesi (SwiftUI + Firebase, prototip).

---

## Lisans / Krediler

Tasarım ve geliştirme: **Batuhan Küçükaydın**.
Ürün görselleri demo amaçlı Unsplash'ten hotlink edilir; ticari kullanımdan önce
lisansların doğrulanması gerekir. Marka işareti, wordmark ve uygulama ikonu proje
sahibine aittir.
