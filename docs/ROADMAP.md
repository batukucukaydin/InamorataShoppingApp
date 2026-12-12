# Inamorata 2.0 — Yol Haritası

Bu doküman, 2024 bitirme projesinin 2.0 sürümüne taşınma planını ve tamamlananları kaydeder.
`v2` dalı, `main` üzerindeki v1 prototipini bozmadan çalışır.

## Tamamlananlar (v2.0)

### 1. Temel
- [x] XcodeGen ile sürüm kontrolüne uygun `.xcodeproj` üretimi
- [x] iOS 17+ hedefi, SwiftUI, `@Observable` tabanlı durum yönetimi
- [x] Üçüncü parti bağımlılık yok; Firebase'e hazır servis protokolleri
- [x] `.gitignore`, README, varlık kataloğu, uygulama ikonu, launch rengi
- [x] Eski `.DS_Store` / `xcuserdata` kirliliğinin temizlenmesi

### 2. Tasarım sistemi
- [x] Koyu editoryal tema: obsidyen zemin, fildişi kartlar, şampanya vurgu
- [x] Serif başlık + geniş harf aralıklı etiket tipografisi
- [x] Koddan üretilen damask doku (`DamaskPattern`)
- [x] Yeniden kullanılabilir butonlar, alanlar, chip'ler, boş durumlar, toast
- [x] Skeleton yükleme, haptik ve yumuşak geçişler
- [x] Özel görsel yükleyici (NSCache + URLCache)

### 3. Çalışan akışlar
- [x] Demo auth: kayıt, giriş, misafir, kalıcı oturum (SHA-256 + salt)
- [x] 12 ürünlü katalog, kategori filtresi, canlı arama, sıralama
- [x] Kalıcı sepet: beden bazlı birleştirme, adet, ücretsiz kargo eşiği
- [x] Favoriler, sipariş geçmişi, hesap ve hakkında sayfaları
- [x] Uçtan uca checkout: form doğrulama, demo ödeme, sipariş onayı
- [x] AR vitrin: zemine yerleştirme, döndürme, ölçekleme, simülatör fallback'i

### 4. Kalite
- [x] Sepet ve auth için birim testleri
- [x] Simülatörde derleme + uçtan uca çalıştırma
- [x] README ve ekran görüntüleri

---

## Sonraki sürüm (v2.1 — Backend)

1. **Firebase Auth adaptörü**
   - `AuthStore` ile aynı arayüzü uygulayan `FirebaseAuthService` yaz.
   - Apple ile giriş ve şifre sıfırlama ekle.
   - `AppModel`'e servis enjeksiyonu yap; demo auth'u koru.
2. **Firestore katalog**
   - `PRODUCTS` koleksiyonu şeması: `id, name, subtitle, category, price, originalPrice,
     sizes, description, highlights, imageURLs, isNew, isFeatured`.
   - `FirestoreCatalogService: CatalogService`.
   - Görselleri Storage'a taşı, `AsyncImage` yerine imzalı URL'ler kullan.
3. **Siparişler**
   - Siparişleri `users/{uid}/orders` altında sakla.
   - Durum akışı (hazırlanıyor → kargoda → teslim edildi) ve bildirimler.
4. **Güvenlik**
   - Firestore kuralları, App Check, API anahtarı kısıtlamaları.
   - `GoogleService-Info.plist`'i repoya koyma; CI'da secret olarak sakla.

## Sonraki sürüm (v2.2 — AR ve içerik)

1. **Gerçek 3D modeller**
   - Mobilya ve aksesuar için `.usdz` dosyaları üret (Photogrammetry veya Blender).
   - `ProductStageNode` yerine `Entity.load(named:)` (RealityKit) veya `SCNScene(named:)`
     yükle; ürün başına `arModelName` alanı ekle.
   - Occlusion, gölge ve ölçek kalibrasyonu.
2. **İçerik**
   - Ürün fotoğraflarını lisansa uygun şekilde barındır.
   - Çok dilli destek (TR/EN), `String Catalog`.
3. **Altyapı**
   - GitHub Actions: `xcodebuild build` + `test`.
   - SwiftFormat / SwiftLint.
   - Ekran görüntüsü testleri (snapshot).
4. **Erişilebilirlik**
   - Dynamic Type, VoiceOver etiketleri, kontrast denetimi.
