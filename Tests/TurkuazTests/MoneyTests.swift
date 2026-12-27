import Foundation
import Testing
import Turkuaz

private let most = TurkishMoney(kurus: .max)
private let least = TurkishMoney(kurus: .min)

/// The same numbers on every run and platform.
struct Seeded: RandomNumberGenerator {
    var state: UInt64 = 2026
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// The edges, and a thousand amounts of every size.
private let samples: [TurkishMoney] = {
    var generator = Seeded()
    let edges: [Int64] = [.min, .min + 1, -100_000, -100, -99, -1, 0, 1, 9, 10, 99, 100, 101, 99_999, 100_000, .max - 1, .max]
    return (edges + (0..<1000).map { Int64.random(in: .min ... .max, using: &generator) >> Int64($0 % 60) }).map { TurkishMoney(kurus: $0) }
}()

private let modes: [NSDecimalNumber.RoundingMode] = [.plain, .bankers, .up, .down]

/// The right answer for `multiplied(by:rounding:)`, worked out in another way: with a whole number of 256 bits instead of decimal digits.
private func exactProduct(_ kurus: Int64, _ factor: Decimal, _ mode: NSDecimalNumber.RoundingMode) -> Int64? {
    var limbs: [UInt64] = [0, 0, 0, 0]
    /// Multiplies the number and adds a digit.
    func multiply(by value: UInt64, adding digit: UInt64 = 0) {
        var carry = digit
        for i in limbs.indices {
            let (high, low) = limbs[i].multipliedFullWidth(by: value)
            let (sum, overflow) = low.addingReportingOverflow(carry)
            limbs[i] = sum
            carry = high + (overflow ? 1 : 0)
        }
    }
    for digit in factor.significand.description { multiply(by: 10, adding: UInt64(digit.wholeNumberValue!)) }
    multiply(by: kurus.magnitude)

    // The part after the comma: its first digit, and whether anything comes after that.
    var first: UInt64 = 0, more = false
    for _ in 0..<max(0, -factor.exponent) {
        more = more || first != 0
        first = 0
        for i in limbs.indices.reversed() { (limbs[i], first) = UInt64(10).dividingFullWidth((first, limbs[i])) }
    }
    for _ in 0..<max(0, factor.exponent) where limbs.dropFirst().allSatisfy({ $0 == 0 }) { multiply(by: 10) }
    guard limbs.dropFirst().allSatisfy({ $0 == 0 }), limbs[0] <= 1 << 63 else { return nil }

    let half = first == 0 && !more ? nil : first == 5 && !more ? 0 : first < 5 ? -1 : 1
    return rounded(limbs[0], half: half, isNegative: (kurus < 0) != (factor.sign == .minus), mode)
}

/// `half` compares what comes after the comma with a half: below zero for less, above zero for more, and `nil` if there is nothing.
private func rounded(_ whole: UInt64, half: Int?, isNegative: Bool, _ mode: NSDecimalNumber.RoundingMode) -> Int64? {
    let goesAway: Bool
    switch mode {
    case .up: goesAway = half != nil && !isNegative
    case .down: goesAway = half != nil && isNegative
    case .bankers where half == 0: goesAway = !whole.isMultiple(of: 2)
    default: goesAway = (half ?? -1) >= 0
    }
    guard whole <= 1 << 63 else { return nil }
    return Int64((isNegative ? "-" : "") + String(whole + (goesAway ? 1 : 0)))
}

/// A whole number of 640 bits, which is enough for the largest divisor. The lowest part comes first.
private struct Wide {
    var limbs = [UInt64](repeating: 0, count: 10)

    init(_ digits: String, zeros: Int) {
        for digit in digits + String(repeating: "0", count: zeros) {
            var carry = UInt64(digit.wholeNumberValue!)
            for i in limbs.indices {
                let (high, low) = limbs[i].multipliedFullWidth(by: 10)
                let (sum, overflow) = low.addingReportingOverflow(carry)
                (limbs[i], carry) = (sum, high + (overflow ? 1 : 0))
            }
        }
    }

    mutating func double() {
        var carry: UInt64 = 0
        for i in limbs.indices { (limbs[i], carry) = (limbs[i] << 1 | carry, limbs[i] >> 63) }
    }

    /// Takes the other number away if it isn't larger.
    mutating func take(_ other: Wide) -> Bool {
        var result = limbs, borrow = false
        for i in limbs.indices {
            let (first, below) = limbs[i].subtractingReportingOverflow(other.limbs[i])
            let (second, again) = first.subtractingReportingOverflow(borrow ? 1 : 0)
            (result[i], borrow) = (second, below || again)
        }
        if !borrow { limbs = result }
        return !borrow
    }
}

/// The right answers for `divided(by:rounding:)` in the order of `modes`, worked out in binary instead of decimal digits.
private func exactQuotients(_ kurus: Int64, _ divisor: Decimal) -> [Int64?] {
    var rest = Wide(String(kurus.magnitude), zeros: max(0, -divisor.exponent))
    var multiples = [Wide(divisor.significand.description, zeros: max(0, divisor.exponent))]
    for _ in 0..<64 {
        multiples.append(multiples.last!)
        multiples[multiples.count - 1].double()
    }
    var tooLarge = rest
    guard !tooLarge.take(multiples[64]) else { return modes.map { _ in nil } }
    var whole: UInt64 = 0
    for bit in (0..<64).reversed() where rest.take(multiples[bit]) { whole |= 1 << UInt64(bit) }

    var half: Int?
    if rest.limbs.contains(where: { $0 != 0 }) {
        rest.double()
        half = rest.take(multiples[0]) ? (rest.limbs.contains { $0 != 0 } ? 1 : 0) : -1
    }
    return modes.map { rounded(whole, half: half, isNegative: (kurus < 0) != (divisor.sign == .minus), $0) }
}

@Suite struct MoneyTests {
    @Test func countsKurus() {
        #expect(TurkishMoney(kurus: 125_050).kurus == 125_050)
        #expect(TurkishMoney(lira: 1250, kurus: 50) == TurkishMoney(kurus: 125_050))
        #expect(TurkishMoney(lira: 1250) == TurkishMoney(kurus: 125_000))
        #expect(TurkishMoney(lira: -1250, kurus: -50) == TurkishMoney(kurus: -125_050))
        #expect(TurkishMoney(lira: 0, kurus: -50) == TurkishMoney(kurus: -50))
        #expect(TurkishMoney.zero.kurus == 0)
        #expect(TurkishMoney(kurus: -1) < .zero && least < most)
    }

    @Test func refusesUnclearOrHugeParts() {
        #expect(TurkishMoney(lira: 1, kurus: 100) == nil)
        #expect(TurkishMoney(lira: 1, kurus: -1) == nil)
        #expect(TurkishMoney(lira: -1, kurus: 1) == nil)
        #expect(TurkishMoney(lira: 1, kurus: .min) == nil)
        #expect(TurkishMoney(lira: .max) == nil)
        #expect(TurkishMoney(lira: .min) == nil)
        #expect(TurkishMoney(lira: .max / 100, kurus: 7) == most)
        #expect(TurkishMoney(lira: .max / 100, kurus: 8) == nil)
        #expect(TurkishMoney(lira: .min / 100, kurus: -8) == least)
        #expect(TurkishMoney(lira: .min / 100, kurus: -9) == nil)
    }

    @Test func calculatesWithoutCrashing() {
        let ten = TurkishMoney(kurus: 1000), one = TurkishMoney(kurus: 1)
        #expect(ten.adding(one)?.kurus == 1001)
        #expect(one.subtracting(ten)?.kurus == -999)
        #expect(ten.multiplied(by: 3)?.kurus == 3000)
        #expect(ten.negated()?.kurus == -1000)

        #expect(most.adding(one) == nil)
        #expect(least.subtracting(one) == nil)
        #expect(TurkishMoney.zero.subtracting(least) == nil)
        #expect(least.negated() == nil)
        #expect(least.multiplied(by: -1) == nil)
        #expect(TurkishMoney(kurus: -1).multiplied(by: .min) == nil)
        #expect(most.multiplied(by: 2) == nil)
        #expect(most.negated()?.kurus == -.max)
        #expect(least.adding(most)?.kurus == -1)
    }

    @Test func sumsInAnyOrder() {
        let one = TurkishMoney(kurus: 1), minusFive = TurkishMoney(kurus: -5)
        #expect(TurkishMoney.sum([]) == .zero)
        #expect(TurkishMoney.sum([one, one, minusFive])?.kurus == -3)
        // The total fits, even though a step on the way doesn't.
        #expect(TurkishMoney.sum([most, one, minusFive]) == TurkishMoney(kurus: .max - 4))
        #expect(TurkishMoney.sum([least, minusFive, most, one, minusFive]) == TurkishMoney(kurus: -10))
        #expect(TurkishMoney.sum([most, one]) == nil)
        #expect(TurkishMoney.sum([least, least]) == nil)
        #expect(TurkishMoney.sum(Array(repeating: most, count: 4)) == nil)
    }

    @Test func roundsOnlyWhenAsked() throws {
        let rate = try #require(Decimal(string: "0.2"))
        #expect(TurkishMoney(kurus: 125_050).multiplied(by: rate, rounding: .plain)?.kurus == 25_010)
        let half = try #require(Decimal(string: "0.5"))
        // 2.5 and 3.5 kuruş, and the same below zero.
        let cases: [(Int64, NSDecimalNumber.RoundingMode, Int64)] = [
            (5, .plain, 3), (7, .plain, 4), (-5, .plain, -3), (5, .bankers, 2), (7, .bankers, 4), (-5, .bankers, -2),
            (5, .down, 2), (5, .up, 3), (-5, .down, -3), (-5, .up, -2),
        ]
        for (kurus, mode, result) in cases {
            #expect(TurkishMoney(kurus: kurus).multiplied(by: half, rounding: mode)?.kurus == result, "\(kurus) \(mode.rawValue)")
        }
        #expect(most.multiplied(by: 1, rounding: .plain) == most)
        #expect(least.multiplied(by: 1, rounding: .plain) == least)
        #expect(most.multiplied(by: 2, rounding: .plain) == nil)
        #expect(most.multiplied(by: .greatestFiniteMagnitude, rounding: .plain) == nil)
        #expect(most.multiplied(by: .nan, rounding: .plain) == nil)
    }

    /// Up to 0.8.0, the product was cut off after about 38 digits and only then rounded.
    @Test(arguments: [
        (6_310_305_856, "0.81113373025068152893031497457735905979", .up, 5_118_501_929),
        (3_698_062_793, "0.73733355681827114935092450173006026618", .bankers, 2_726_705_793),
        (-2_125_509_084, "0.97546174730909783305353307066835382201", .down, -2_073_352_806),
        // The limits hold for the rounded amount.
        (.max, "1.00000000000000000005", .plain, .max),
        (.max, "1.00000000000000000005", .up, nil),
        (.min, "1.00000000000000000005", .bankers, .min),
        (.min, "1.00000000000000000005", .down, nil),
        (.min, "-1", .plain, nil),
        (.min, "-0.99999999999999999999", .down, .max),
        (.min, "-0.99999999999999999999", .up, nil),
    ] as [(Int64, String, NSDecimalNumber.RoundingMode, Int64?)])
    func roundsTheExactProduct(kurus: Int64, factor: String, mode: NSDecimalNumber.RoundingMode, result: Int64?) throws {
        let factor = try #require(Decimal(string: factor))
        #expect(TurkishMoney(kurus: kurus).multiplied(by: factor, rounding: mode)?.kurus == result)
        #expect(exactProduct(kurus, factor, mode) == result)
    }

    @Test func roundsRightNextToEveryBoundary() throws {
        var generator = Seeded()
        var wrong: [String] = []
        var beside = 0
        for round in 0..<1500 {
            let kurus = Int64.random(in: .min ... .max, using: &generator) >> Int64(round % 50)
            let half = Int64.random(in: .min ... .max, using: &generator) >> Int64(round % 47 + 1)
            guard kurus != 0, half != 0 else { continue }
            // The product is next to a whole or a half kuruş, and the last digit decides on which side.
            let close = Decimal(half) / (Decimal(kurus) * 2)
            for step in -1...1 {
                let factor = Decimal(sign: close.sign, exponent: close.exponent, significand: close.significand + Decimal(step))
                let results = modes.map { TurkishMoney(kurus: kurus).multiplied(by: factor, rounding: $0)?.kurus }
                if results != modes.map({ exactProduct(kurus, factor, $0) }) { wrong.append("\(kurus) * \(factor)") }
                if Set(results).count > 1 { beside += 1 }
            }
        }
        #expect(wrong.isEmpty, "\(wrong.count) wrong, for example \(wrong.first ?? "")")
        #expect(beside > 3000)
    }

    @Test func multipliesByExtremeFactors() throws {
        let largest = Decimal.greatestFiniteMagnitude.significand
        var wrong: [String] = []
        for exponent in -127...127 {
            for factor in [1, 5, largest].map({ Decimal(sign: .plus, exponent: exponent, significand: $0) }) {
                for factor in [factor, -factor] {
                    for kurus in [.min, -3, -1, 0, 1, 2, .max] as [Int64] {
                        for mode in modes where TurkishMoney(kurus: kurus).multiplied(by: factor, rounding: mode)?.kurus != exactProduct(kurus, factor, mode) {
                            wrong.append("\(kurus) * \(factor) \(mode.rawValue)")
                        }
                    }
                }
            }
        }
        #expect(wrong.isEmpty, "\(wrong.count) wrong, for example \(wrong.first ?? "")")
        for mode in modes {
            #expect(most.multiplied(by: .nan, rounding: mode) == nil)
            #expect(least.multiplied(by: 0, rounding: mode) == .zero)
            #expect(TurkishMoney.zero.multiplied(by: .greatestFiniteMagnitude, rounding: mode) == .zero)
            #expect(TurkishMoney(kurus: 1).multiplied(by: -.greatestFiniteMagnitude, rounding: mode) == nil)
        }
    }

    @Test(arguments: [
        (12_000, "1.2", .plain, 10_000),
        (15, "1.2", .plain, 13),
        (15, "1.2", .bankers, 12),
        (-15, "1.2", .plain, -13),
        (-15, "1.2", .up, -12),
        (15, "-1.2", .down, -13),
        (10_000, "3", .plain, 3333),
        (10_000, "3", .up, 3334),
        (1, "0.0001", .plain, 10_000),
        (0, "-7", .up, 0),
        (.max, "1", .up, .max),
        (.min, "1", .down, .min),
        (.min, "-1", .plain, nil),
        (.max, "0.5", .plain, nil),
        // The limits hold for the rounded amount.
        (.max, "0.99999999999999999999", .plain, .max),
        (.max, "0.99999999999999999999", .up, nil),
        (.min, "0.99999999999999999999", .bankers, .min),
        (.min, "0.99999999999999999999", .down, nil),
        (.min, "-1.00000000000000000001", .down, .max),
        (.min, "-1.00000000000000000001", .up, nil),
        (100, "0", .plain, nil),
        (0, "0", .plain, nil),
    ] as [(Int64, String, NSDecimalNumber.RoundingMode, Int64?)])
    func divides(kurus: Int64, divisor: String, mode: NSDecimalNumber.RoundingMode, result: Int64?) throws {
        #expect(TurkishMoney(kurus: kurus).divided(by: try #require(Decimal(string: divisor)), rounding: mode)?.kurus == result)
    }

    @Test func dividesRightOnAndNextToEveryBoundary() throws {
        var generator = Seeded()
        var wrong: [String] = []
        var beside = 0, exact = 0
        func check(_ kurus: Int64, _ divisor: Decimal) {
            let results = modes.map { TurkishMoney(kurus: kurus).divided(by: divisor, rounding: $0)?.kurus }
            if results != exactQuotients(kurus, divisor) { wrong.append("\(kurus) / \(divisor)") }
            if Set(results).count > 1 { beside += 1 }
        }
        for round in 0..<1000 {
            let kurus = Int64.random(in: .min ... .max, using: &generator) >> Int64(round % 50)
            let half = Int64.random(in: .min ... .max, using: &generator) >> Int64(round % 47 + 1)
            guard kurus != 0, half != 0 else { continue }
            // The quotient is next to a whole or a half kuruş, and the last digit decides on which side.
            let close = Decimal(kurus) * 2 / Decimal(half)
            for step in -1...1 {
                check(kurus, Decimal(sign: close.sign, exponent: close.exponent, significand: close.significand + Decimal(step)))
            }
            // Exactly a half: an odd number of halves, times the same number above and below.
            let odd = Int64.random(in: -1_000_000...1_000_000, using: &generator) * 2 + 1, same = Int64.random(in: 1...1_000_000, using: &generator)
            check(odd * same, Decimal(same * 2))
            let bankers = TurkishMoney(kurus: odd * same).divided(by: Decimal(same * 2), rounding: .bankers)
            if bankers?.kurus.isMultiple(of: 2) == true { exact += 1 }
        }
        #expect(wrong.isEmpty, "\(wrong.count) wrong, for example \(wrong.first ?? "")")
        #expect(beside > 2500 && exact > 950)
    }

    @Test func dividesByExtremeNumbers() throws {
        let largest = Decimal.greatestFiniteMagnitude.significand
        var wrong: [String] = []
        for exponent in [-127, -126, -90, -60] + (-42...42) + [60, 90, 126, 127] {
            for divisor in [1, 5, largest].map({ Decimal(sign: .plus, exponent: exponent, significand: $0) }) {
                for kurus in [.min, -3, 0, 1, .max] as [Int64] {
                    for divisor in [divisor, -divisor] {
                        let results = modes.map { TurkishMoney(kurus: kurus).divided(by: divisor, rounding: $0)?.kurus }
                        if results != exactQuotients(kurus, divisor) { wrong.append("\(kurus) / \(divisor)") }
                    }
                }
            }
        }
        #expect(wrong.isEmpty, "\(wrong.count) wrong, for example \(wrong.first ?? "")")
        for mode in modes {
            #expect(most.divided(by: .nan, rounding: mode) == nil)
            #expect(TurkishMoney.zero.divided(by: .leastNonzeroMagnitude, rounding: mode) == .zero)
            #expect(TurkishMoney(kurus: 1).divided(by: .leastNonzeroMagnitude, rounding: mode) == nil)
            #expect(least.divided(by: .greatestFiniteMagnitude, rounding: mode)?.kurus == (mode == .down ? -1 : 0))
        }
    }

    @Test func convertsToDecimalAndBack() throws {
        #expect(TurkishMoney(kurus: 125_050).decimalValue == Decimal(string: "1250.5"))
        for money in samples { #expect(TurkishMoney(decimalValue: money.decimalValue) == money) }
        for text in ["0.001", "1.005", "1.00000000000000000000000000000000000001", "92233720368547758.08", "1e60", "-92233720368547758.09"] {
            #expect(TurkishMoney(decimalValue: try #require(Decimal(string: text))) == nil, "\(text)")
        }
        #expect(TurkishMoney(decimalValue: .nan) == nil)
        #expect(TurkishMoney(decimalValue: .greatestFiniteMagnitude) == nil)
        #expect(TurkishMoney(decimalValue: try #require(Decimal(string: "19.990")))?.kurus == 1999)
    }

    @Test func isStoredAsKurus() throws {
        #expect(String(decoding: try JSONEncoder().encode([TurkishMoney(kurus: 125_050), least]), as: UTF8.self) == "[125050,-9223372036854775808]")
        #expect(try JSONDecoder().decode([TurkishMoney].self, from: Data("[125050,-9223372036854775808]".utf8)) == [TurkishMoney(kurus: 125_050), least])
        for json in ["[1250.5]", "[9223372036854775808]", "[1e30]", #"["1.250,50"]"#, "[null]"] {
            #expect(throws: DecodingError.self) { try JSONDecoder().decode([TurkishMoney].self, from: Data(json.utf8)) }
        }
    }
}

@Suite struct MoneyFormatTests {
    @Test(arguments: [
        (0, "₺0,00"), (5, "₺0,05"), (-5, "-₺0,05"), (100, "₺1,00"), (99_999, "₺999,99"), (100_000, "₺1.000,00"), (125_050, "₺1.250,50"),
        (-123_456_789, "-₺1.234.567,89"), (.max, "₺92.233.720.368.547.758,07"), (.min, "-₺92.233.720.368.547.758,08"),
    ] as [(Int64, String)])
    func formats(kurus: Int64, text: String) {
        #expect(TurkishMoney(kurus: kurus).formatted == text)
        #expect("\(TurkishMoney(kurus: kurus))" == text)
    }

    @Test func hasOtherStyles() {
        let money = TurkishMoney(kurus: -125_050)
        #expect(money.formatted(.sign) == "-₺1.250,50")
        #expect(money.formatted(.abbreviation) == "-1.250,50 TL")
        #expect(money.formatted(.code) == "-1.250,50 TRY")
        #expect(money.formatted(.number) == "-1.250,50")
    }

    @Test func readsBackEveryStyle() {
        for money in samples {
            for style in [TurkishMoney.Style.sign, .abbreviation, .code, .number] {
                #expect(TurkishMoney(money.formatted(style)) == money, "\(money.formatted(style))")
            }
        }
    }

    @Test(arguments: [
        ("1.250,50", 125_050), ("1250,50", 125_050), ("1250", 125_000), ("1.250", 125_000), ("1,5", 150), ("0,05", 5), ("007", 700),
        ("₺ 1.250,50", 125_050), ("1.250,50₺", 125_050), ("tl 5", 500), (" 5 TL\u{A0}", 500), ("5try", 500), ("-5", -500), ("\u{2212}5 TL", -500),
        ("-0", 0), ("92233720368547758,07", .max), ("-92.233.720.368.547.758,08", .min),
    ] as [(String, Int64)])
    func reads(text: String, kurus: Int64) throws {
        #expect(try TurkishMoney(validating: text).kurus == kurus)
        #expect(TurkishMoney(text)?.kurus == kurus)
    }

    @Test(arguments: [
        // English numbers, and more than two decimals. Guessing here could be wrong by a factor of 100 or 1000.
        ("1.25", .invalidFormat), ("1250.50", .invalidFormat), ("1,250.50", .invalidFormat), ("1,250", .invalidFormat), ("1,005", .invalidFormat),
        ("1,250,000", .invalidFormat), ("0.250", .invalidFormat),
        ("12.50,00", .invalidFormat), ("1250.000", .invalidFormat), ("1..250", .invalidFormat), (".250", .invalidFormat), ("1.250.", .invalidFormat),
        (",50", .invalidFormat), ("5,", .invalidFormat), ("5,,5", .invalidFormat), ("1 250", .invalidFormat), ("--5", .invalidFormat), ("5-", .invalidFormat),
        ("₺-5", .invalidFormat), ("- 5", .invalidFormat), ("₺5 TL", .invalidFormat), ("5 TL TL", .invalidFormat), ("LT 5", .invalidFormat),
        ("5 USD", .invalidCharacters), ("$5", .invalidCharacters), ("٥", .invalidCharacters), ("5\u{301}", .invalidCharacters), ("1e5", .invalidCharacters),
        ("+5", .invalidCharacters), ("5\n5", .invalidCharacters),
        ("", .invalidLength), ("  ", .invalidLength), ("-", .invalidLength), ("TL", .invalidLength),
        ("92233720368547758,08", .invalidLength), ("-92233720368547758,09", .invalidLength), ("92233720368547759", .invalidLength),
    ] as [(String, ValidationError)])
    func refusesToGuess(text: String, error: ValidationError) {
        #expect(throws: error) { try TurkishMoney(validating: text) }
        #expect(TurkishMoney(text) == nil)
    }

    @Test func refusesVeryLongText() {
        #expect(throws: ValidationError.invalidLength) { try TurkishMoney(validating: String(repeating: "9", count: 100_000)) }
        #expect(TurkishMoney(String(repeating: "0", count: 100_000) + "5")?.kurus == 500)
    }
}

@Suite struct MoneyWordsTests {
    @Test(arguments: [
        (0, "sıfır lira"), (100, "bir lira"), (1, "bir kuruş"), (50, "elli kuruş"), (-50, "eksi elli kuruş"), (1_000, "on lira"), (1_100, "on bir lira"),
        (10_000, "yüz lira"), (10_100, "yüz bir lira"), (20_000, "iki yüz lira"), (65_035, "altı yüz elli lira otuz beş kuruş"),
        (100_000, "bin lira"), (100_100, "bin bir lira"), (125_050, "bin iki yüz elli lira elli kuruş"), (200_000, "iki bin lira"),
        (1_100_000, "on bir bin lira"), (2_100_000, "yirmi bir bin lira"), (10_100_000, "yüz bir bin lira"),
        (100_000_000, "bir milyon lira"), (100_100_000, "bir milyon bin lira"), (100_000_100, "bir milyon bir lira"),
        (100_000_000_000, "bir milyar lira"), (100_000_000_000_000, "bir trilyon lira"), (100_000_000_000_000_000, "bir katrilyon lira"),
        (-199_999, "eksi bin dokuz yüz doksan dokuz lira doksan dokuz kuruş"),
        (.max, "doksan iki katrilyon iki yüz otuz üç trilyon yedi yüz yirmi milyar üç yüz altmış sekiz milyon beş yüz kırk yedi bin yedi yüz elli sekiz lira yedi kuruş"),
        (.min, "eksi doksan iki katrilyon iki yüz otuz üç trilyon yedi yüz yirmi milyar üç yüz altmış sekiz milyon beş yüz kırk yedi bin yedi yüz elli sekiz lira sekiz kuruş"),
    ] as [(Int64, String)])
    func writes(kurus: Int64, words: String) {
        #expect(TurkishMoney(kurus: kurus).words() == words)
    }

    /// The language institute's example: 650,35 is written `altıyüzelli` and `otuzbeş` on a cheque.
    @Test func joinsNumbersForCheques() {
        #expect(TurkishMoney(kurus: 65_035).words(joined: true) == "altıyüzelli lira otuzbeş kuruş")
        #expect(TurkishMoney(kurus: -100_100_000).words(joined: true) == "eksi birmilyonbin lira")
        #expect(TurkishMoney.zero.words(joined: true) == "sıfır lira")
    }

    /// Adds the words up again, to check the ones nobody read.
    @Test func wordsGiveTheSameNumber() throws {
        let small = [
            "sıfır": 0, "bir": 1, "iki": 2, "üç": 3, "dört": 4, "beş": 5, "altı": 6, "yedi": 7, "sekiz": 8, "dokuz": 9, "on": 10, "yirmi": 20, "otuz": 30,
            "kırk": 40, "elli": 50, "altmış": 60, "yetmiş": 70, "seksen": 80, "doksan": 90,
        ] as [String: Int64]
        let large = ["bin": 1000, "milyon": 1_000_000, "milyar": 1_000_000_000, "trilyon": 1_000_000_000_000, "katrilyon": 1_000_000_000_000_000] as [String: Int64]
        for money in samples {
            var total: Int64 = 0, lira: Int64 = 0, group: Int64 = 0, sign: Int64 = 1
            for word in money.words().split(separator: " ").map(String.init) {
                if let value = small[word] { group += value }
                else if word == "yüz" { group = max(group, 1) * 100 }
                else if let scale = large[word] { lira += max(group, 1) * scale; group = 0 }
                else if word == "lira" { total += sign * (lira + group) * 100; group = 0 }
                else if word == "kuruş" { total += sign * group }
                else { try #require(word == "eksi"); sign = -1 }
            }
            #expect(total == money.kurus, "\(money.words())")
        }
    }
}
