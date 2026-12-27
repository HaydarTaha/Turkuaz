import Foundation
import Testing
import Turkuaz

private func sorted(_ texts: [String]) -> [String] { texts.sorted { $0.turkishPrecedes($1) } }

/// Texts of every kind in the order they should have. No two of them are equal.
private let ordered = [
    "", " ", "\u{1680}", "\u{3000}", "  a", " a", "\u{3000}b", " c", "!", "'", "-", "=", "≠", "₺", "՚", "、", "＄", "0", "1", "10", "1a", "2", "9", "a", "A", "á", "â", "Á", "Â", "a a", "a-a", "a₺", "a1", "aa", "aA", "Aa", "AA",
    "aâ", "âa", "ab", "c", "ç", "Ç", "ḉ", "d", "ı", "I", "ıa", "i", "İ", "í", "î", "Í", "Î", "ia", "j", "kar", "Kar", "kâr", "Kâr", "karı", "kârı", "kari",
    "o", "ö", "ȫ", "ȫ\u{20E3}", "pz", "q", "r", "s", "ṡ", "sz", "ş", "u", "û", "uz", "ü", "ǘ", "v", "w", "x", "y", "z", "zz", "ß", "α", "Α", "ω", "б", "Б", "я", "א", "ا", "٣", "ก", "한", "™", "≤", "あ", "中",
    "👨‍👩‍👧", "😀",
]

@Suite struct SortingTests {
    @Test func followsTheAlphabet() {
        let small = "abcçdefgğhıijklmnoöpqrsştuüvwxyz".map(String.init)
        let capital = "ABCÇDEFGĞHIİJKLMNOÖPQRSŞTUÜVWXYZ".map(String.init)
        #expect(small.count == 32)
        #expect(sorted(small.reversed()) == small)
        #expect(sorted(capital.reversed()) == capital)
        #expect(sorted((capital + small).reversed()) == zip(small, capital).flatMap { [$0, $1] })
        for (small, capital) in zip(small, capital) {
            #expect(small.turkishUppercased() == capital)
        }
    }

    @Test func sortsAllProvinces() {
        let names = [
            "Adana", "Adıyaman", "Afyonkarahisar", "Ağrı", "Aksaray", "Amasya", "Ankara", "Antalya", "Ardahan", "Artvin", "Aydın", "Balıkesir",
            "Bartın", "Batman", "Bayburt", "Bilecik", "Bingöl", "Bitlis", "Bolu", "Burdur", "Bursa", "Çanakkale", "Çankırı", "Çorum", "Denizli",
            "Diyarbakır", "Düzce", "Edirne", "Elazığ", "Erzincan", "Erzurum", "Eskişehir", "Gaziantep", "Giresun", "Gümüşhane", "Hakkâri", "Hatay",
            "Iğdır", "Isparta", "İstanbul", "İzmir", "Kahramanmaraş", "Karabük", "Karaman", "Kars", "Kastamonu", "Kayseri", "Kırıkkale", "Kırklareli",
            "Kırşehir", "Kilis", "Kocaeli", "Konya", "Kütahya", "Malatya", "Manisa", "Mardin", "Mersin", "Muğla", "Muş", "Nevşehir", "Niğde",
            "Ordu", "Osmaniye", "Rize", "Sakarya", "Samsun", "Siirt", "Sinop", "Sivas", "Şanlıurfa", "Şırnak", "Tekirdağ", "Tokat", "Trabzon",
            "Tunceli", "Uşak", "Van", "Yalova", "Yozgat", "Zonguldak",
        ]
        #expect(sorted(Province.all.map(\.name)) == names)
    }

    @Test func districtsAreAlreadyInOrder() {
        for province in Province.all { #expect(sorted(province.districts.reversed()) == province.districts) }
    }

    @Test func hasOneOrderForEveryText() {
        for (i, left) in ordered.enumerated() {
            for (j, right) in ordered.enumerated() {
                #expect(left.turkishPrecedes(right) == (i < j), "\(left) \(right)")
                // Letters with separate accents are the same text.
                #expect(left.decomposedStringWithCanonicalMapping.turkishPrecedes(right.precomposedStringWithCanonicalMapping) == (i < j))
                #expect(left.precomposedStringWithCanonicalMapping.turkishPrecedes(right.decomposedStringWithCanonicalMapping) == (i < j))
            }
        }
    }

    /// What the guide says about spaces and signs, for every scalar that Unicode has. In 17 parts, so that they run side by side.
    @Test(arguments: 0...16 as ClosedRange<UInt32>)
    func putsEveryCharacterInItsGroup(plane: UInt32) {
        let lastCommonSign = "\u{20CF}", firstDigit = "0", lastLetter = "Z"
        var wrong: [String] = [], previousSign: String?
        for value in plane << 16...plane << 16 | 0xFFFF {
            guard let scalar = Unicode.Scalar(value) else { continue }
            let text = String(scalar), character = Character(scalar)
            // Without its marks, such as = for ≠.
            guard let base = text.decomposedStringWithCanonicalMapping.unicodeScalars.first else { continue }
            let isCommon = base.value <= 0xBF || (0x2000...0x206F).contains(base.value) || (0x20A0...0x20CF).contains(base.value)
            let isRight: Bool
            if scalar.properties.isWhitespace {
                // The same place as a normal space, so what follows decides.
                isRight = "\(text)a".turkishPrecedes(" b") && " a".turkishPrecedes("\(text)b") && text.turkishPrecedes("\u{0}")
            } else if isCommon || text == "ı" {
                continue    // The other tests cover the table and the letters.
            } else if character.isPunctuation || character.isCurrencySymbol {
                isRight = lastCommonSign.turkishPrecedes(text) && text.turkishPrecedes(firstDigit) && "\(text)\u{301}".turkishPrecedes(firstDigit)
                    && text.turkishPrecedes("\(text)\u{301}") && (base != scalar || previousSign?.turkishPrecedes(text) ?? true)
                if base == scalar { previousSign = "\(text)\u{301}" }
            } else {
                isRight = lastLetter.turkishPrecedes(text)
            }
            if !isRight { wrong.append(String(value, radix: 16)) }
        }
        #expect(wrong.isEmpty, "\(wrong.count): \(wrong.prefix(10))")
    }

    @Test func isConsistentForRandomTexts() {
        // Pieces that can join into other characters, such as separate accents, emoji parts, line breaks and a zero.
        let pieces = ["a", "A", "ı", "I", "i", "İ", "s", "ş", "u", "ü", "z", "1", " ", "\u{A0}", "\r", "\n", "'", "\u{0}", "ß", "Я", "я", "中", "👩", "\u{200D}", "🇹", "🇷"]
            + ["\u{301}", "\u{302}", "\u{307}", "\u{308}", "\u{327}", "\u{304}", "\u{20E3}", "\u{1100}", "\u{1161}", "\u{37E}", ";", "\u{212A}", "\u{1FEF}", "\u{B4}", "\u{1FFD}"]
            + ["\u{1680}", "\u{3000}", "、", "＄", "՚", "\u{2329}", "\u{3008}", "=", "\u{338}", "≤", "٣"]
        var generator = Seeded()
        let texts = (0..<100).map { _ in (0..<Int.random(in: 0...4, using: &generator)).map { _ in pieces.randomElement(using: &generator)! }.joined() }
        var wrong: [[String]] = []
        for a in texts {
            for b in texts {
                let precedes = a.turkishPrecedes(b), follows = b.turkishPrecedes(a)
                if (precedes, follows) == (true, true) || (!precedes && !follows) != (a == b) { wrong.append([a, b]) }
                guard precedes else { continue }
                for c in texts where b.turkishPrecedes(c) && !a.turkishPrecedes(c) { wrong.append([a, b, c]) }
            }
        }
        #expect(wrong.isEmpty, "\(wrong.prefix(3).map { $0.map { $0.unicodeScalars.map(\.value) } })")
        #expect(sorted(texts) == sorted(texts.shuffled(using: &generator)))
    }
}
