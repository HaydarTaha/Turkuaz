import Foundation

/// An exact amount of Turkish lira, counted in kuruş.
///
/// It holds up to about 92 quadrillion lira, above or below zero. Calculations return `nil` when the result doesn't fit, so an amount from a
/// server can't crash your app. Nothing is rounded unless you ask for it.
///
/// It's stored as a whole number of kuruş: 1.250,50 lira is `125050`.
public struct TurkishMoney: RawRepresentable, Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    /// The whole amount in kuruş, the same as `kurus`.
    public let rawValue: Int64

    /// Creates an amount from the whole number of kuruş, the same as `init(kurus:)`.
    public init(rawValue: Int64) {
        self.rawValue = rawValue
    }

    /// Creates an amount from the whole number of kuruş: `125050` is 1.250,50 lira.
    public init(kurus: Int64) {
        self.init(rawValue: kurus)
    }

    /// Creates an amount from lira and the kuruş after the comma. For a negative amount, both are zero or less.
    ///
    /// Returns `nil` if `kurus` is 100 or more, if one part is negative and the other positive, or if the amount is too large.
    public init?(lira: Int64, kurus: Int64 = 0) {
        guard (-99...99).contains(kurus), lira == 0 || kurus == 0 || (lira < 0) == (kurus < 0) else { return nil }
        guard let total = Self(kurus: lira).multiplied(by: 100)?.adding(Self(kurus: kurus)) else { return nil }
        self = total
    }

    /// Creates an amount from lira. Returns `nil` if there are more than two decimals, or if it's too large.
    ///
    /// Swift turns a literal such as `19.99` into a `Double` first, even for a `Decimal`. Use `Decimal(string: "19.99")` instead.
    public init?(decimalValue: Decimal) {
        guard !decimalValue.isNaN, decimalValue.rounded(to: 2, .plain) == decimalValue,
              let money = Self(wholeKurus: Decimal(sign: decimalValue.sign, exponent: decimalValue.exponent + 2, significand: decimalValue.significand))
        else { return nil }
        self = money
    }

    /// Reads an amount the way it's written in Turkish, such as `1.250,50`, `1250,5`, `₺1.250` or `1.250,50 TL`.
    ///
    /// A dot only separates groups of three digits, and a comma only comes before one or two decimals. Anything else throws
    /// `ValidationError.invalidFormat`, also `1.25` and `1,250.50`, because guessing could be wrong by a factor of 100.
    /// An amount that is too large throws `ValidationError.invalidLength`.
    public init(validating text: String) throws(ValidationError) {
        self.init(kurus: try TurkishMoneyParser.kurus(in: text))
    }

    /// Reads the same text as `init(validating:)`, and returns `nil` for the rest.
    public init?(_ text: String) {
        guard let value = try? Self(validating: text) else { return nil }
        self = value
    }

    /// Decodes a whole number of kuruş. The error for anything else doesn't contain it.
    public init(from decoder: any Decoder) throws {
        self = try decodeValidated(from: decoder) { (kurus: Int64) in Self(kurus: kurus) }
    }

    private init?(wholeKurus: Decimal) {
        // Plain digits on every platform, or `NaN`. The number conversions of NSDecimalNumber wrap around instead of failing.
        guard let kurus = Int64(wholeKurus.description) else { return nil }
        self.init(kurus: kurus)
    }

    /// ₺0,00
    public static let zero = TurkishMoney(kurus: 0)

    /// The whole amount in kuruş, for example `125050` for 1.250,50 lira.
    public var kurus: Int64 { rawValue }

    /// The amount in lira, without rounding.
    public var decimalValue: Decimal {
        Decimal(sign: kurus < 0 ? .minus : .plus, exponent: -2, significand: Decimal(kurus.magnitude))
    }

    /// Whether the left amount is smaller.
    public static func < (left: TurkishMoney, right: TurkishMoney) -> Bool { left.kurus < right.kurus }
}

// MARK: - Calculations

extension TurkishMoney {
    /// The sum of the two amounts, or `nil` if it's too large.
    public func adding(_ other: TurkishMoney) -> TurkishMoney? {
        Self(kurus.addingReportingOverflow(other.kurus))
    }

    /// This amount without the other one, or `nil` if the result is too large.
    public func subtracting(_ other: TurkishMoney) -> TurkishMoney? {
        Self(kurus.subtractingReportingOverflow(other.kurus))
    }

    /// This amount a whole number of times, or `nil` if the result is too large.
    public func multiplied(by factor: Int64) -> TurkishMoney? {
        Self(kurus.multipliedReportingOverflow(by: factor))
    }

    /// This amount times any number, such as a rate, rounded to a whole kuruş in the way you choose. Returns `nil` if the result is too large.
    ///
    /// The product is exact and is rounded only once. The factor has to be exact too: `1 / 1.2` isn't, so use
    /// ``divided(by:rounding:)`` to take 20% tax out of a price.
    ///
    /// `.plain` rounds half a kuruş away from zero, and `.bankers` rounds it to the even kuruş. Which one is right depends on your rules.
    public func multiplied(by factor: Decimal, rounding: NSDecimalNumber.RoundingMode) -> TurkishMoney? {
        guard !factor.isNaN else { return nil }
        // `Decimal` keeps about 38 digits of a product and cuts off the rest, and rounding that can give the wrong kuruş. So this multiplies the
        // way it's done on paper, with every digit. All digits here are in reverse, the last one first.
        let left = Array(Self.digits(of: kurus.magnitude).reversed())
        let right = Array(Self.digits(of: factor.significand).reversed())
        var product = [Int](repeating: 0, count: left.count + right.count)
        for (i, a) in left.enumerated() { for (j, b) in right.enumerated() { product[i + j] += a * b } }
        for i in product.indices.dropLast() {
            product[i + 1] += product[i] / 10
            product[i] %= 10
        }

        // The exponent says how many digits come after the comma, or how many zeros are missing at the end.
        let decimals = max(0, -factor.exponent)
        let firstDecimal = product.indices.contains(decimals - 1) ? product[decimals - 1] : 0
        let hasMore = product.prefix(max(0, decimals - 1)).contains { $0 != 0 }
        let whole = [Int](repeating: 0, count: max(0, factor.exponent)) + product.dropFirst(decimals)
        let rest: Rest = switch (firstDecimal, hasMore) {
        case (0, false): .none
        case (0...4, _): .lessThanHalf
        case (5, false): .half
        default: .moreThanHalf
        }
        return Self(wholeDigits: whole.reversed(), rest: rest, isNegative: (kurus < 0) != (factor.sign == .minus), rounding: rounding)
    }

    /// This amount divided by any number, rounded to a whole kuruş in the way you choose. Returns `nil` if you divide by zero, or if the result is
    /// too large.
    ///
    /// Divide by `1.2` to take 20% tax out of a price. The quotient is exact and is rounded only once, with the same ways of rounding as
    /// ``multiplied(by:rounding:)``.
    ///
    /// The parts of a split amount are rounded too, so together they can be a few kuruş more or less than the whole.
    public func divided(by divisor: Decimal, rounding: NSDecimalNumber.RoundingMode) -> TurkishMoney? {
        guard !divisor.isNaN, !divisor.isZero else { return nil }
        // Long division, as it's done on paper, because `Decimal` cuts a quotient off too. The first digit comes first here. An exponent below zero
        // adds zeros to the amount, and one above zero adds them to the divisor.
        let amount = Self.digits(of: kurus.magnitude) + [Int](repeating: 0, count: max(0, -divisor.exponent))
        let divisorDigits = Self.digits(of: divisor.significand) + [Int](repeating: 0, count: max(0, divisor.exponent))
        var quotient: [Int] = []
        var rest: [Int] = []
        for digit in amount {
            if !rest.isEmpty || digit != 0 { rest.append(digit) }
            var count = 0
            while !Self.isLess(rest, divisorDigits) {
                Self.subtract(divisorDigits, from: &rest)
                count += 1
            }
            quotient.append(count)
        }

        // The rest is half of the divisor if the other part of the divisor is just as large.
        var other = divisorDigits
        Self.subtract(rest, from: &other)
        let part: Rest = rest.isEmpty ? .none : rest == other ? .half : Self.isLess(rest, other) ? .lessThanHalf : .moreThanHalf
        return Self(wholeDigits: quotient, rest: part, isNegative: (kurus < 0) != (divisor.sign == .minus), rounding: rounding)
    }

    /// What comes after the comma of an exact result.
    private enum Rest {
        case none, lessThanHalf, half, moreThanHalf
    }

    /// Rounds an exact result to a whole kuruş. The digits start with the first one, and can have zeros before it.
    private init?(wholeDigits: some Sequence<Int>, rest: Rest, isNegative: Bool, rounding: NSDecimalNumber.RoundingMode) {
        var total: UInt64 = 0
        for digit in wholeDigits {
            let (tenfold, tooLarge) = total.multipliedReportingOverflow(by: 10)
            let (next, overflow) = tenfold.addingReportingOverflow(UInt64(digit))
            guard !tooLarge, !overflow else { return nil }
            total = next
        }
        // `total` has no sign, so rounding up makes it larger only above zero, and rounding down only below.
        let addsOne = switch rounding {
        case .up: !isNegative && rest != .none
        case .down: isNegative && rest != .none
        case .bankers: rest == .moreThanHalf || (rest == .half && total % 2 == 1)
        default: rest == .half || rest == .moreThanHalf
        }
        let limit = (isNegative ? Int64.min : .max).magnitude
        guard total < limit || (total == limit && !addsOne) else { return nil }
        if addsOne { total += 1 }
        self.init(kurus: isNegative ? Int64(truncatingIfNeeded: 0 &- total) : Int64(total))
    }

    private static func digits(of number: some CustomStringConvertible) -> [Int] {
        number.description.compactMap(\.wholeNumberValue)
    }

    /// Both start with their first digit, which isn't zero. Zero has no digits.
    private static func isLess(_ left: [Int], _ right: [Int]) -> Bool {
        left.count == right.count ? left.lexicographicallyPrecedes(right) : left.count < right.count
    }

    /// The number has to be at least as large as the one that is taken away.
    private static func subtract(_ digits: [Int], from number: inout [Int]) {
        let offset = number.count - digits.count
        for i in digits.indices.reversed() {
            number[offset + i] -= digits[i]
            var borrow = offset + i
            while number[borrow] < 0 {
                number[borrow] += 10
                number[borrow - 1] -= 1
                borrow -= 1
            }
        }
        number.removeFirst(number.prefix { $0 == 0 }.count)
    }

    /// The same amount with the other sign. Returns `nil` only for the lowest possible amount.
    public func negated() -> TurkishMoney? {
        TurkishMoney.zero.subtracting(self)
    }

    /// The sum of all amounts, or `nil` if it's too large. The order doesn't matter.
    public static func sum(_ amounts: some Sequence<TurkishMoney>) -> TurkishMoney? {
        var total: Int64 = 0
        // How often the total went past the top, minus how often it went past the bottom.
        var wraps = 0
        for amount in amounts {
            let (value, overflow) = total.addingReportingOverflow(amount.kurus)
            if overflow { wraps += amount.kurus > 0 ? 1 : -1 }
            total = value
        }
        return wraps == 0 ? TurkishMoney(kurus: total) : nil
    }

    private init?(_ result: (partialValue: Int64, overflow: Bool)) {
        guard !result.overflow else { return nil }
        self.init(kurus: result.partialValue)
    }
}

// MARK: - Text

extension TurkishMoney {
    /// How the currency is written next to the number.
    public enum Style: Sendable {
        /// `₺1.250,50`, the way the central bank asks for it in tables and charts.
        case sign
        /// `1.250,50 TL`, for running text.
        case abbreviation
        /// `1.250,50 TRY`, with the international code.
        case code
        /// `1.250,50`
        case number
    }

    /// The amount with the lira sign, for example `₺1.250,50` or `-₺1.250,50`. It's the same on every device and in every language.
    public var formatted: String { formatted(.sign) }

    /// The amount with the currency written the way you choose. Every style can be read back.
    public func formatted(_ style: Style) -> String {
        let (lira, kurus) = kurus.magnitude.quotientAndRemainder(dividingBy: 100)
        let digits = Array(String(lira))
        var number = kurus < 10 ? ",0\(kurus)" : ",\(kurus)"
        for end in stride(from: digits.count, to: 0, by: -3) {
            number = (end > 3 ? "." : "") + String(digits[max(0, end - 3)..<end]) + number
        }
        let sign = rawValue < 0 ? "-" : ""
        switch style {
        case .sign: return "\(sign)₺\(number)"
        case .abbreviation: return "\(sign)\(number) TL"
        case .code: return "\(sign)\(number) TRY"
        case .number: return sign + number
        }
    }

    /// The same as `formatted`.
    public var description: String { formatted }

    /// The amount in Turkish words, for example `bin iki yüz elli lira elli kuruş`.
    ///
    /// Pass `joined: true` to write each number as one word, as in `binikiyüzelli lira elli kuruş`. The language institute asks for that on
    /// cheques and other commercial papers. Whether a document is valid depends on more than this, so check its own rules.
    public func words(joined: Bool = false) -> String {
        let (lira, kurus) = kurus.magnitude.quotientAndRemainder(dividingBy: 100)
        let separator = joined ? "" : " "
        var parts = rawValue < 0 ? ["eksi"] : []
        if lira > 0 || kurus == 0 { parts.append(Self.words(for: lira).joined(separator: separator) + " lira") }
        if kurus > 0 { parts.append(Self.words(for: kurus).joined(separator: separator) + " kuruş") }
        return parts.joined(separator: " ")
    }

    private static let ones = ["", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"]
    private static let tens = ["", "on", "yirmi", "otuz", "kırk", "elli", "altmış", "yetmiş", "seksen", "doksan"]
    private static let scales = ["", "bin", "milyon", "milyar", "trilyon", "katrilyon"]

    private static func words(for number: UInt64) -> [String] {
        guard number > 0 else { return ["sıfır"] }
        var words: [String] = []
        var rest = number
        for scale in scales {
            let group = Int(rest % 1000)
            rest /= 1000
            guard group > 0 else { continue }
            // One hundred is `yüz` and one thousand is `bin`, but one million is `bir milyon`.
            let hundreds = group / 100
            let start = group == 1 && scale == "bin" ? [] : [hundreds > 1 ? ones[hundreds] : "", hundreds > 0 ? "yüz" : "", tens[group / 10 % 10], ones[group % 10]]
            words = (start + [scale]).filter { !$0.isEmpty } + words
        }
        return words
    }
}

private enum TurkishMoneyParser {
    static let spaces: Set<Character> = [" ", "\u{A0}"]
    static let marks = ["₺", "TL", "TRY"].map(Array.init)

    static func kurus(in text: String) throws(ValidationError) -> Int64 {
        // "-" is on keyboards, and "−" is the real minus sign that some apps write.
        var rest = text.trimmed.map { $0 == "\u{2212}" ? "-" : $0.isASCII ? Character($0.uppercased()) : $0 }[...]
        guard rest.allSatisfy({ ($0.isASCII && $0.isWholeNumber) || spaces.contains($0) || "-.,₺TLRY".contains($0) }) else { throw .invalidCharacters }
        trim(&rest)
        let isNegative = rest.first == "-"
        if isNegative { rest.removeFirst() }
        if let mark = marks.first(where: { rest.starts(with: $0) }) {
            rest.removeFirst(mark.count)
            trim(&rest)
        } else if let mark = marks.first(where: { rest.reversed().starts(with: $0.reversed()) }) {
            rest.removeLast(mark.count)
            while let last = rest.last, spaces.contains(last) { rest.removeLast() }
        }
        guard !rest.isEmpty else { throw .invalidLength }

        let parts = rest.split(separator: ",", omittingEmptySubsequences: false)
        let groups = parts[0].split(separator: ".", omittingEmptySubsequences: false)
        let decimals = parts.count == 2 ? parts[1] : ["0"]
        guard parts.count <= 2, (1...2).contains(decimals.count), !groups[0].isEmpty,
              groups.count == 1 || (groups[0].count <= 3 && groups[0].first != "0" && groups.dropFirst().allSatisfy { $0.count == 3 })
        else { throw .invalidFormat }

        // Counts down from zero, because the lowest amount has no positive twin.
        var total: Int64 = 0
        let characters = Array(groups.joined()) + Array(decimals) + (decimals.count == 1 ? ["0"] : [])
        for character in characters {
            guard let digit = character.wholeNumberValue else { throw .invalidFormat }
            let (tenfold, tooLarge) = total.multipliedReportingOverflow(by: 10)
            let (next, overflow) = tenfold.subtractingReportingOverflow(Int64(digit))
            guard !tooLarge, !overflow else { throw .invalidLength }
            total = next
        }
        guard isNegative || total != .min else { throw .invalidLength }
        return isNegative ? total : -total
    }

    private static func trim(_ text: inout ArraySlice<Character>) {
        while let first = text.first, spaces.contains(first) { text.removeFirst() }
        while let last = text.last, spaces.contains(last) { text.removeLast() }
    }
}

extension Decimal {
    fileprivate func rounded(to scale: Int, _ mode: NSDecimalNumber.RoundingMode) -> Decimal {
        var value = self
        var result = Decimal()
        NSDecimalRound(&result, &value, scale, mode)
        return result
    }
}
