import Foundation
import Testing
import Turkuaz

private let most = TurkishMoney(kurus: .max)
private let least = TurkishMoney(kurus: .min)

/// The same numbers on every run and platform.
private struct Seeded: RandomNumberGenerator {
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
