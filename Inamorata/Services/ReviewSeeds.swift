import Foundation

enum ReviewSeeds {

    static let reviews: [String: [ProductReview]] = {
        var result: [String: [ProductReview]] = [:]

        func add(_ productID: String, _ author: String, _ rating: Int, _ comment: String, daysAgo: Int) {
            let review = ProductReview(
                id: "seed-\(productID)-\(daysAgo)",
                productID: productID,
                author: author,
                rating: rating,
                comment: comment,
                date: Date().addingTimeInterval(-Double(daysAgo) * 86_400)
            )
            result[productID, default: []].append(review)
        }

        add("aurora-coat", "Defne A.", 5, "Kumaşı beklediğimden çok daha yumuşak, bedenim tam oldu. Şehirde hem şık hem sıcak tutuyor.", daysAgo: 9)
        add("aurora-coat", "Mert K.", 4, "Rengi fotoğraftaki gibi. Fermuar kalitesi iyi; biraz daha uzun olmasını isterdim.", daysAgo: 21)

        add("onyx-runner", "Ece T.", 5, "Deri kalitesi harika, ilk günden rahat. Günlük kullanım için favorim oldu.", daysAgo: 6)
        add("onyx-runner", "Can B.", 4, "Kalıbı biraz dar, bir numara büyük almanızı öneririm.", daysAgo: 18)

        add("meridian-watch", "Selin Y.", 5, "Kadranı çok sade ve şık. Kutuda gelmesi de ayrı bir incelik.", daysAgo: 14)
        add("meridian-watch", "Arda D.", 4, "Kayışı ilk başta sert ama birkaç günde oturdu. Zaman tutuşu kusursuz.", daysAgo: 30)

        add("nuit-parfum", "Zeynep S.", 5, "Kalıcılığı inanılmaz. Amber seven herkesin denemesini öneririm.", daysAgo: 4)
        add("nuit-parfum", "Bora E.", 5, "Akşam için mükemmel bir iz. Fazla ağır değil, tam kıvamında.", daysAgo: 27)

        add("atelier-bag", "İpek M.", 5, "Günlük kullanım için ideal; iç hacmi geniş, dışı çok zarif.", daysAgo: 11)
        add("atelier-bag", "Deniz C.", 4, "Derisi yumuşak. Omuz askısı biraz daha kalın olabilirdi.", daysAgo: 33)

        add("eclipse-glasses", "Nil K.", 5, "Polarize cam gerçekten fark ediyor. Hafif ve yüzde çok iyi duruyor.", daysAgo: 8)
        add("eclipse-glasses", "Emre H.", 4, "Kılıfı çok şık. Çerçeve biraz sıkı ama memnunum.", daysAgo: 22)

        add("nocturne-headphones", "Gizem O.", 5, "Gürültü engelleme beklentimin üzerinde; pil gerçekten uzun gidiyor.", daysAgo: 3)
        add("nocturne-headphones", "Tolga R.", 4, "Ses dengesi çok iyi. Kulak yastıkları biraz büyük ama rahat.", daysAgo: 16)

        add("studio-camera", "Aslı P.", 5, "Düşük ışıkta başarısı beni şaşırttı. Gövde sağlam, kadranlar sezgisel.", daysAgo: 19)
        add("studio-camera", "Kerem V.", 4, "Video kalitesi harika. Yedek batarya almanızı öneririm.", daysAgo: 41)

        add("luna-sofa", "Melis A.", 5, "Kumaşı yumuşak, rengi tam göründüğü gibi. Oturma derinliği çok rahat.", daysAgo: 5)
        add("luna-sofa", "Okan Ş.", 4, "Kurulumu kolaydı. Teslimat biraz gecikti ama değdi.", daysAgo: 35)

        add("atelier-lamp", "Sena D.", 5, "Işığı çok sıcak; akşamları evin havasını değiştiriyor.", daysAgo: 7)
        add("atelier-lamp", "Barış G.", 4, "Pirinç kalitesi güzel, abajuru biraz daha büyük bekliyordum.", daysAgo: 24)

        add("sculpt-chair", "Nazlı B.", 5, "Çok şık ve oturması rahat. Küçük ama sağlam.", daysAgo: 13)
        add("sculpt-chair", "Yiğit U.", 4, "Kumaşı güzel. Sandalyenin yüksekliği masama tam uydu.", daysAgo: 29)

        add("oak-table", "Pelin K.", 5, "Masif olduğu her hâlinden belli; ağır ve çok kaliteli.", daysAgo: 10)
        add("oak-table", "Sarp Y.", 5, "Teslimat özenliydi, yüzeyi çiziksiz geldi. Aile için ideal.", daysAgo: 38)

        return result
    }()
}
