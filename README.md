# INAMORATA — v2.0

> Karanlıkta parlayan bir gardırop. Küratörlü bir butik deneyimi, artırılmış gerçeklikle.

Inamorata, 2024 bitirme projesinin sıfırdan yeniden yazılmış, tasarım odaklı 2. sürümü.
Koyu editoryal bir görsel dil, çalışan bir alışveriş akışı ve SceneKit tabanlı bir AR
vitrini içeriyor.

---

## Ekranlar

| Atölye | Keşfet | Ürün | Sepet |
| --- | --- | --- | --- |
| ![](docs/screenshots/home.jpg) | ![](docs/screenshots/search.jpg) | ![](docs/screenshots/product.jpg) | ![](docs/screenshots/cart.jpg) |

| Giriş | AR Vitrin | Ödeme | Sipariş |
| --- | --- | --- | --- |
| ![](docs/screenshots/auth.jpg) | ![](docs/screenshots/ar.jpg) | ![](docs/screenshots/checkout.jpg) | ![](docs/screenshots/success.jpg) |

| Profil | Siparişler |
| --- | --- |
| ![](docs/screenshots/profile.jpg) | ![](docs/screenshots/orders.jpg) |

> Ekran görüntüleri iPhone 17 Pro simülatöründe alınmıştır.

---

## Özellikler

- **Editoryal tasarım sistemi** — koyu obsidyen zemin, fildişi kartlar, şampanya vurgular,
  serif başlıklar, koddan üretilen damask doku, skeleton yükleme ve haptik geri bildirim.
- **Demo kimlik doğrulama** — kayıt, giriş ve misafir modu; şifreler SHA-256 + salt ile
  yalnızca cihazda saklanır, oturum kalıcıdır.
- **Katalog** — 12 küratörlü ürün, kategori filtreleri, canlı arama, sıralama.
- **Sepet** — kalıcı sepet, beden bazlı birleştirme, adet yönetimi, ücretsiz kargo eşiği.
- **Favoriler ve siparişler** — kalıcı favori listesi, sipariş geçmişi.
- **Uçtan uca ödeme** — adres ve kart doğrulama, demo ödeme simülasyonu, sipariş onay ekranı.
- **AR vitrin** — zemine yerleştirme, sürükleyerek döndürme, pinch ile ölçeklendirme;
  simülatörde zarif bir önizleme. (Gerçek cihaz + kamera izni gerektirir.)
- **Sıfır üçüncü parti bağımlılık** — yalnızca Apple framework'leri.

---

## Gereksinimler

- Xcode 16 veya üzeri (Xcode 27 ile doğrulandı)
- iOS 17.0+ hedefi
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)

`.xcodeproj` repoda hazır. Şema veya dosya yapısını değiştirirseniz yeniden üretin:

```bash
xcodegen generate
open Inamorata.xcodeproj
```

Ardından `Inamorata` şemasını seçip bir iPhone simülatöründe çalıştırın.
Gerçek cihaz için Signing & Capabilities bölümünden takımınızı seçin.

### Demo kullanım

- **Üye Ol** ile herhangi bir e-posta ve en az 6 karakterlik şifreyle hesap oluşturun.
- Ya da **Misafir olarak devam et** seçeneğini kullanın.
- Tüm veriler cihazda (UserDefaults) tutulur; uygulamayı silmek verileri sıfırlar.

### AR notu

AR, simülatörde desteklenmez; uygulama otomatik olarak önizleme moduna geçer.
Gerçek cihazda ilk açılışta kamera izni istenir. `NSCameraUsageDescription`
`project.yml` içinde tanımlıdır.

---

## Mimari

```
Inamorata/
├── App/                  # Uygulama girişi, kök yönlendirme, AppModel, sekmeler
├── DesignSystem/         # Tema, tipografi, bileşenler, alanlar, görsel yükleyici
├── Models/               # Product, CartLine, Order, UserProfile
├── Services/             # AuthStore, CartStore, WishlistStore, OrderStore, katalog
├── Features/
│   ├── Auth/             # Giriş / kayıt / misafir
│   ├── Home/             # Vitrin, kategori rafı, yeni gelenler, ürün kartları
│   ├── Search/           # Canlı arama, filtre, sıralama
│   ├── Product/          # Galeri, beden, adet, AR girişi, sabit satın alma çubuğu
│   ├── Cart/             # Sepet, kargo eşiği, özet
│   ├── Checkout/         # Adres + kart doğrulama, demo ödeme, başarı ekranı
│   ├── Profile/          # Profil, siparişler, favoriler, hesap, hakkında
│   └── AR/               # SceneKit vitrin, jestler, simülatör önizlemesi
└── Resources/            # Varlık kataloğu, marka logosu, uygulama ikonu
```

- **Durum yönetimi:** iOS 17 `@Observable` + environment enjeksiyonu.
- **Kalıcılık:** `UserDefaults` üzerinde JSON (sepet, favoriler, siparişler, oturum, kullanıcılar).
- **Görseller:** özel `ImageLoader` (NSCache + URLCache) ve `RemoteImage` bileşeni.
- **Testler:** `InamorataTests` — sepet kuralları ve kimlik doğrulama akışları.

### Firebase'e geçiş

Veri katmanı protokol tabanlıdır:

- `CatalogService` → Firestore ürün koleksiyonunu okuyan bir uygulama yazın.
- `AuthStore` → Firebase Auth ile aynı genel API'yi koruyan bir servis.
- `AppModel` başlatıcısı zaten katalog enjeksiyonuna açık.

Ayrıntılı adımlar: [`docs/ROADMAP.md`](docs/ROADMAP.md).

---

## Testler

```bash
xcodebuild test \
  -project Inamorata.xcodeproj \
  -scheme Inamorata \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

---

## Sürüm geçmişi

- **v2.0 (2026)** — sıfırdan SwiftUI yeniden yazımı; yeni tasarım sistemi, çalışan
  auth/sepet/ödeme akışları, AR vitrin, testler.
- **v1.0 (2024)** — ilk bitirme projesi (SwiftUI + Firebase, prototip).
  Eski sürüm `main` dalında ve git geçmişinde korunuyor.

---

## Lisans / Krediler

Tasarım ve geliştirme: **Batuhan Küçükaydın**.
Ürün görselleri demo amaçlı Unsplash'ten hotlink edilir; ticari kullanımdan önce
lisansların doğrulanması gerekir. Marka logosu ve uygulama ikonu proje sahibine aittir.
