import Foundation

enum CatalogData {

    private static func unsplash(_ id: String, width: Int = 1200) -> String {
        "https://images.unsplash.com/\(id)?q=80&w=\(width)&auto=format&fit=crop"
    }

    static let products: [Product] = [

        Product(
            id: "aurora-coat",
            name: "Aurora Bomber",
            subtitle: "Kaşmir karışımı, hafif dolgulu",
            category: .giyim,
            price: 8_750,
            originalPrice: 10_900,
            sizes: ["XS", "S", "M", "L", "XL"],
            description: "Uzun kış akşamları için tasarlandı. Yumuşak kaşmir karışımı kumaşı, hafif dolgusu ve sade kesimiyle gün boyu konfor sunuyor. Zamansız bir dış giyim parçası; hem şehirde hem seyahatte.",
            highlights: [
                "%70 yün, %30 kaşmir dokuma",
                "Çift yönlü fermuar, derin yan cepler",
                "İtalya'da küratörlü üretim"
            ],
            imageURLs: [
                unsplash("photo-1591047139829-d91aecb6caea"),
                unsplash("photo-1539533018447-63fcce2678e3")
            ],
            isNew: true,
            isFeatured: true
        ),

        Product(
            id: "onyx-runner",
            name: "Onyx Runner",
            subtitle: "El yapımı deri sneaker",
            category: .giyim,
            price: 4_290,
            originalPrice: nil,
            sizes: ["39", "40", "41", "42", "43", "44"],
            description: "Atölyede elde dikilen deri gövde, yumuşak tabanla buluşuyor. Gün boyu konfor için iç astarı nefes alan kumaşla kaplandı; her kombinle uyum sağlayan sade bir silüet.",
            highlights: [
                "Tam dana derisi gövde",
                "El dikimi taban birleşimi",
                "Nefes alabilen iç astar"
            ],
            imageURLs: [
                unsplash("photo-1542291026-7eec264c27ff"),
                unsplash("photo-1600269452121-4f2416e55c28")
            ],
            isNew: true,
            isFeatured: false
        ),

        Product(
            id: "meridian-watch",
            name: "Meridian Saat",
            subtitle: "İsviçre mekanizma, safir cam",
            category: .aksesuar,
            price: 12_500,
            originalPrice: 14_900,
            sizes: ["Tek Beden"],
            description: "Zamanı bir aksesuar gibi taşımak için. Fırçalanmış çelik kasa, safir cam ve el dikişi deri kayış. Sade kadranı, günün her saatinde sakin bir zarafet taşıyor.",
            highlights: [
                "İsviçre quartz mekanizma",
                "Çizilmeye dayanıklı safir cam",
                "5 ATM su direnci"
            ],
            imageURLs: [
                unsplash("photo-1523275335684-37898b6baf30"),
                unsplash("photo-1524805444758-089113d48a6d")
            ],
            isNew: true,
            isFeatured: false
        ),

        Product(
            id: "nuit-parfum",
            name: "Nuit Parfüm",
            subtitle: "Amber, oud ve vanilya",
            category: .aksesuar,
            price: 1_850,
            originalPrice: nil,
            sizes: ["50 ml", "100 ml"],
            description: "Gecenin ilk saatleri için. Amber ve oud'un derinliği, vanilyanın yumuşaklığıyla dengeleniyor. Teninizde saatler boyunca kalan, aidiyet hissi veren bir iz.",
            highlights: [
                "Amber, oud, vanilya ve tonka",
                "24 saate kadar kalıcılık",
                "El doldurma, cam şişe"
            ],
            imageURLs: [
                unsplash("photo-1541643600914-78b084683601"),
                unsplash("photo-1594035910387-fea47794261f")
            ],
            isNew: false,
            isFeatured: false
        ),

        Product(
            id: "atelier-bag",
            name: "Atelier Çanta",
            subtitle: "El dikişi, vejetaryen deri",
            category: .aksesuar,
            price: 3_890,
            originalPrice: nil,
            sizes: ["Tek Beden"],
            description: "Günlük kullanım için tasarlandı; iç hacmi geniş, dış silüeti net. Yumuşak vejetaryen deri, zamanla sizin kullanımınıza göre karakter kazanıyor. Ayarlanabilir omuz askısıyla elde ya da omuzda.",
            highlights: [
                "Sertifikalı vejetaryen deri",
                "Mıknatıslı kapak, iç bölme",
                "Ayarlanabilir omuz askısı"
            ],
            imageURLs: [
                unsplash("photo-1548036328-c9fa89d128fa"),
                unsplash("photo-1584917865442-de89df76afd3")
            ],
            isNew: false,
            isFeatured: false
        ),

        Product(
            id: "eclipse-glasses",
            name: "Eclipse Gözlük",
            subtitle: "Asetat çerçeve, polarize cam",
            category: .aksesuar,
            price: 1_450,
            originalPrice: 1_790,
            sizes: ["Tek Beden"],
            description: "Yüz hatlarını öne çıkaran ince asetat çerçeve, polarize camlarla tamamlandı. Güneşin sert yansımalarını keserken kontrastı yüksek tutan bir görüş sunuyor.",
            highlights: [
                "Polarize, UV400 cam",
                "İtalyan asetat çerçeve",
                "Ahşap sert kılıf dahil"
            ],
            imageURLs: [
                unsplash("photo-1572635196237-14b3f281503f")
            ],
            isNew: false,
            isFeatured: false
        ),

        Product(
            id: "nocturne-headphones",
            name: "Nocturne Kulaklık",
            subtitle: "Aktif gürültü engelleme, 40 saat",
            category: .elektronik,
            price: 2_990,
            originalPrice: 3_490,
            sizes: ["Tek Beden"],
            description: "Şehir gürültüsünü kapatıp kendi sesinize çekilin. Yumuşak deri kulak yastıkları, dengeli bas profili ve 40 saate kadar pil ömrü. Tek şarjla uzun yolculuklara eşlik eder.",
            highlights: [
                "Adaptif aktif gürültü engelleme",
                "40 saate kadar pil ömrü",
                "USB-C hızlı şarj, katlanabilir gövde"
            ],
            imageURLs: [
                unsplash("photo-1505740420928-5e560c06d30e")
            ],
            isNew: true,
            isFeatured: false
        ),

        Product(
            id: "studio-camera",
            name: "Studio Kamera",
            subtitle: "Tam kare sensör, 4K video",
            category: .elektronik,
            price: 24_900,
            originalPrice: nil,
            sizes: ["Tek Beden"],
            description: "Günlük anları ve atölye çekimlerini aynı gövdede toplayan kompakt bir makine. Tam kare sensörü düşük ışıkta bile detayı korur; sade kadranları sayesinde odak hep karede kalır.",
            highlights: [
                "24 MP tam kare sensör",
                "4K 60 fps video",
                "Tek lensle hafif seyahat"
            ],
            imageURLs: [
                unsplash("photo-1516035069371-29a1b244cc32")
            ],
            isNew: false,
            isFeatured: false
        ),

        Product(
            id: "luna-sofa",
            name: "Luna Koltuk",
            subtitle: "Kadife döşeme, masif ayak",
            category: .ev,
            price: 24_900,
            originalPrice: 27_500,
            sizes: ["Tek Beden"],
            description: "Oturma odanızın merkezine yerleşecek yumuşak bir hacim. Kadife dokusu ışığı yutarken masif ahşap ayaklar yapıya sıcaklık katıyor. Derin oturumu, uzun akşamlar için tasarlandı.",
            highlights: [
                "Yüksek dayanımlı kadife kumaş",
                "Masif meşe ayaklar",
                "Sökülebilir, yıkanabilir kılıf"
            ],
            imageURLs: [
                unsplash("photo-1555041469-a586c61ea9bc"),
                unsplash("photo-1493663284031-b7e3aefcae8e")
            ],
            isNew: false,
            isFeatured: false
        ),

        Product(
            id: "atelier-lamp",
            name: "Atelier Lamba",
            subtitle: "Pirinç gövde, el yapımı abajur",
            category: .ev,
            price: 2_150,
            originalPrice: nil,
            sizes: ["Tek Beden"],
            description: "Sıcak ışığıyla köşenizi yumuşatan bir masa lambası. Fırçalanmış pirinç gövde zamanla patina kazanır; el yapımı abajuru ışığı yumuşak bir tona çevirir.",
            highlights: [
                "Fırçalanmış pirinç gövde",
                "El yapımı keten abajur",
                "Dimmerli anahtar"
            ],
            imageURLs: [
                unsplash("photo-1507473885765-e6ed057f782c"),
                unsplash("photo-1543198126-a8ad8e47fb22")
            ],
            isNew: true,
            isFeatured: false
        ),

        Product(
            id: "sculpt-chair",
            name: "Sculpt Sandalye",
            subtitle: "Meşe iskelet, keten döşeme",
            category: .ev,
            price: 5_400,
            originalPrice: nil,
            sizes: ["Tek Beden"],
            description: "Heykel gibi duran, oturması rahat bir sandalye. Masif meşe iskeleti ve doğal keten döşemesiyle sade bir köşe oluşturur. Yemek masasının ucunda ya da tek başına bir okuma köşesinde.",
            highlights: [
                "Masif meşe iskelet",
                "Doğal keten döşeme",
                "El zımparası ve yağlı yüzey"
            ],
            imageURLs: [
                unsplash("photo-1567538096630-e0c55bd6374c"),
                unsplash("photo-1592078615290-033ee584e267")
            ],
            isNew: false,
            isFeatured: false
        ),

        Product(
            id: "oak-table",
            name: "Meşe Masa",
            subtitle: "Masif meşe, doğal yağlı yüzey",
            category: .ev,
            price: 8_900,
            originalPrice: nil,
            sizes: ["Tek Beden"],
            description: "Dört kişilik, sade ve sağlam bir yemek masası. Masif meşe yüzeyi doğal yağla korundu; yıllar içinde kahve fincanlarının bıraktığı izlerle hikâyesini tamamlayacak.",
            highlights: [
                "Masif meşe, FSC sertifikalı",
                "Doğal yağlı koruma",
                "160 × 80 cm yüzey"
            ],
            imageURLs: [
                unsplash("photo-1533090161767-e6ffed986c88")
            ],
            isNew: false,
            isFeatured: false
        )
    ]

    static let collections: [EditorialCollection] = [

        EditorialCollection(
            id: "winter-atelier",
            title: "Kış Atölyesi",
            subtitle: "Ağır kumaşlar, sıcak tonlar",
            note: "Uzun akşamlar, sıcak ışıklar ve teni saran kumaşlar. Kışın ritmine eşlik eden parçaları bir araya getirdik; her biri bir diğerini tamamlayacak şekilde seçildi.",
            imageURLs: [
                unsplash("photo-1539533018447-63fcce2678e3")
            ],
            productIDs: ["aurora-coat", "meridian-watch", "atelier-lamp", "nuit-parfum"]
        ),

        EditorialCollection(
            id: "midnight",
            title: "Gece Yarısı",
            subtitle: "Karanlıkta parlayan detaylar",
            note: "Gece yarısının sakinliği için derin notalar, mat dokular ve loş ışıkta parlayan küçük detaylar. Gündüzden geceye geçen bir gardırop.",
            imageURLs: [
                unsplash("photo-1541643600914-78b084683601")
            ],
            productIDs: ["nuit-parfum", "eclipse-glasses", "nocturne-headphones", "atelier-bag"]
        ),

        EditorialCollection(
            id: "quiet-home",
            title: "Sakin Ev",
            subtitle: "Doğal ahşap, yumuşak kadife",
            note: "Evin sessiz köşeleri için doğal ahşap, yumuşak kadife ve sıcak ışıkla kurulmuş bir denge. Acele etmeden, kendi ritminde yaşayan parçalar.",
            imageURLs: [
                unsplash("photo-1493663284031-b7e3aefcae8e")
            ],
            productIDs: ["luna-sofa", "sculpt-chair", "oak-table", "atelier-lamp"]
        )
    ]
}
