# Inamorata — Yol Haritası

Bu doküman, 2024 bitirme projesinin 3.0 sürümüne taşınma planını ve tamamlananları kaydeder.
`v3` dalı, `main` üzerindeki v1 prototipini ve `v2.0` etiketini bozmadan çalışır.

## Tamamlananlar (v3.0)

### 1. Marka kimliği
- [x] Koddan çizilen quatrefoil marka işareti ve serif/tracked wordmark
- [x] Yeniden üretilebilir script ile yeni uygulama ikonu (`scripts/generate-brand-assets.swift`)
- [x] Statik launch markı + animasyonlu in-app splash
- [x] Auth, ana sayfa, koleksiyon, profil ve hakkında ekranlarında yeni marka dili
- [x] Koyu editoryal tasarım: serif başlıklar, damask doku, şampanya vurgular

### 2. Editoryal içerik
- [x] Üç koleksiyon: Kış Atölyesi, Gece Yarısı, Sakin Ev
- [x] Koleksiyon hero'su, editör notu ve koleksiyona özel ürün grid'i
- [x] "Son baktıklarınız" ve ilgili ürün rafları

### 3. Ürün deneyimi
- [x] Yıldız özeti, yorum listesi, yorum yazma akışı ve kalıcı kullanıcı yorumları
- [x] Beden rehberi (giyim, ayakkabı, tek beden)
- [x] Ürün paylaşımı (ShareLink)
- [x] Gelişmiş filtre sayfası: fiyat aralığı, beden, sadece yeni gelenler

### 4. Sepet & sipariş
- [x] İndirim kodları (`INAMORATA10`, `ATELIER20`), kalıcı ve siparişe işlenen indirim
- [x] Sipariş durumu zaman çizelgesi ve sipariş detay ekranı
- [x] "Yeniden sipariş" ile ürünleri sepete geri ekleme
- [x] Sipariş oluştururken indirim/kargo/toplam tutarlılığı

### 5. Teknik
- [x] Actor tabanlı görsel boru hattı: in-flight tekilleştirme, boyut küçültme, URLCache
- [x] Gizlilik manifesti (`PrivacyInfo.xcprivacy`)
- [x] GitHub Actions birim test CI'ı
- [x] 30 birim testi + 1 uçtan uca UI testi
- [x] Yeniden üretilebilir marka varlıkları ve XcodeGen projesi

---

## Sonraki sürüm (v3.1 — Backend)

1. **Firebase Auth adaptörü**
   - `AuthStore` ile aynı arayüzü uygulayan `FirebaseAuthService`.
   - Apple ile giriş, şifre sıfırlama, e-posta doğrulama.
   - Demo auth'u geliştirme ortamında koru.
2. **Firestore katalog**
   - `PRODUCTS` ve `COLLECTIONS` koleksiyon şemaları.
   - `FirestoreCatalogService: CatalogService` (async fetch + cache).
   - Görselleri Storage'a taşı; imzalı URL'ler ve yerel önbellek.
3. **Siparişler**
   - `users/{uid}/orders` altında saklama.
   - Durum akışını gerçek kargo olaylarına bağlama; push bildirimleri.
4. **Güvenlik**
   - Firestore kuralları, App Check, API anahtarı kısıtlamaları.
   - `GoogleService-Info.plist`'i repoya koyma; CI secret'ı olarak sakla.

## Sonraki sürüm (v3.2 — AR ve içerik)

1. **Gerçek 3D modeller**
   - Mobilya ve aksesuar için `.usdz` dosyaları üret.
   - `ProductStageNode` yerine `Entity.load(named:)` (RealityKit) veya
     `SCNScene(named:)` kullan; ürün başına `arModelName` alanı ekle.
   - Occlusion, gölge ve ölçek kalibrasyonu.
2. **İçerik & erişilebilirlik**
   - Ürün fotoğraflarını lisansa uygun şekilde barındır.
   - Çok dilli destek (TR/EN), String Catalog.
   - Dynamic Type, VoiceOver etiketleri, kontrast denetimi.
3. **Altyapı**
   - UI testlerini CI'da gecelik çalıştırma.
   - SwiftFormat / SwiftLint.
   - Ekran görüntüsü testleri (snapshot).
   - App Store metadata ve gizlilik beyanı.
