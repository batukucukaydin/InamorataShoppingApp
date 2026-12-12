import Foundation

enum Formatters {

    private static let priceFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    /// 8750 -> "₺8.750"
    static func price(_ value: Int) -> String {
        let formatted = priceFormatter.string(from: NSNumber(value: value)) ?? "\(value)"
        return "₺" + formatted
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    static func date(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }

    /// 4242424242424242 -> "4242 4242 4242 4242"
    static func cardNumber(_ raw: String) -> String {
        let digits = String(raw.filter(\.isNumber).prefix(16))
        var groups: [String] = []
        var index = digits.startIndex

        while index < digits.endIndex {
            let end = digits.index(index, offsetBy: 4, limitedBy: digits.endIndex) ?? digits.endIndex
            groups.append(String(digits[index..<end]))
            index = end
        }

        return groups.joined(separator: " ")
    }

    /// 1226 -> "12/26"
    static func expiry(_ raw: String) -> String {
        let digits = String(raw.filter(\.isNumber).prefix(4))
        guard digits.count > 2 else { return digits }
        return String(digits.prefix(2)) + "/" + String(digits.dropFirst(2))
    }

    static func lastFour(_ raw: String) -> String {
        String(raw.filter(\.isNumber).suffix(4))
    }
}
