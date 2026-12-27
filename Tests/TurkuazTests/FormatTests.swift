import Foundation
import Testing
@testable import Turkuaz

@Suite struct TurkishIBANTests {
    let example = "TR330006100519786457841326"

    @Test(arguments: ["TR330006100519786457841326", "TR33 0006 1005 1978 6457 8413 26", "tr33 0006 1005 1978 6457 8413 26"])
    func accepts(text: String) {
        #expect(TurkishIBAN(text)?.rawValue == example)
    }

    @Test(arguments: ["", "TR", "330006100519786457841326", "DE89370400440532013000", "TR33000610051978645784132", "TR3300061005197864578413260", "TR33000610051978645784132A"])
    func rejects(text: String) {
        #expect(TurkishIBAN(text) == nil)
    }

    @Test func rejectsEverySingleTypo() {
        var characters = Array(example)
        for index in characters.indices.dropFirst(2) {
            let original = characters[index]
            for digit in "0123456789" where digit != original {
                characters[index] = digit
                #expect(TurkishIBAN(String(characters)) == nil)
            }
            characters[index] = original
        }
    }

    @Test func acceptsTheCentralBankExample() {
        #expect(TurkishIBAN("TR47 0000 1001 0000 0350 9300 01") != nil)
    }

    @Test func acceptsLettersOnlyInTheAccountNumber() {
        #expect(TurkishIBAN("TR26000610ABCD5678901234XY")?.accountNumber == "ABCD5678901234XY")
        #expect(TurkishIBAN("tr26 0006 10ab cd56 7890 1234 xy")?.rawValue == "TR26000610ABCD5678901234XY")
        #expect(TurkishIBAN("TR26000610ABCD5678901234XZ") == nil)
        #expect(TurkishIBAN("TR26000610ÇBCD5678901234XY") == nil)
        // A letter in the bank code or the reserved digit is wrong even when the check digits match.
        for start in ["A0061", "0006A", "00061"] {
            let rest = start == "00061" ? "A0519786457841326" : "00519786457841326"
            for check in 0...99 {
                #expect(TurkishIBAN("TR" + (check < 10 ? "0" : "") + "\(check)" + start + rest) == nil)
            }
        }
    }

    @Test func rejectsAReservedDigitOtherThanZero() {
        // Exactly one pair of check digits matches each account, so trying them all includes the matching one.
        func validCount(reserved: Int) -> Int {
            (0...99).count { check in
                TurkishIBAN("TR" + (check < 10 ? "0" : "") + "\(check)00061\(reserved)0519786457841326") != nil
            }
        }
        #expect(validCount(reserved: 0) == 1)
        for reserved in 1...9 {
            #expect(validCount(reserved: reserved) == 0)
        }
    }

    /// 00, 01 and 99 leave the same remainder as 97, 98 and 02, but the calculation only gives 02 to 98.
    @Test func rejectsCheckDigitsThatAreNeverGivenOut() {
        #expect(TurkishIBAN("TR020006100000000000000044") != nil)
        #expect(TurkishIBAN("TR990006100000000000000044") == nil)
        // Among any 97 accounts in a row, each pair from 02 to 98 comes up once.
        for account in 0..<97 {
            let rest = "000610" + String(repeating: "0", count: 16 - String(account).count) + String(account)
            let valid = (0...99).map { ($0 < 10 ? "0" : "") + String($0) }.filter { TurkishIBAN("TR" + $0 + rest) != nil }
            #expect(valid.count == 1 && !["00", "01", "99"].contains(valid.first), "\(rest): \(valid)")
        }
    }

    @Test func splitsIntoParts() throws {
        let iban = try #require(TurkishIBAN(example))
        #expect(iban.bankCode == "00061")
        #expect(iban.accountNumber == "0519786457841326")
        #expect(iban.formatted == "TR33 0006 1005 1978 6457 8413 26")
        #expect("\(iban)" == "TR33 **** 1326")
    }
}

@Suite struct PhoneNumberTests {
    @Test(arguments: ["5321234567", "05321234567", "0532 123 45 67", "(0532) 123-45-67", "+90 532 123 45 67", "+90 (532) 123 45 67", "905321234567", "00905321234567", " +90 532.123.45.67 "])
    func accepts(text: String) {
        #expect(PhoneNumber(text)?.rawValue == "5321234567")
    }

    @Test(arguments: ["", "532123456", "53212345678", "+1 532 123 4567", "+5321234567", "0 632 123 45 67", "0532 123 45 6x", "112", "0532+1234567", "0213 345 67 89", "0238 345 67 89", "0399 345 67 89", "0212 145 67 89", "0212 045 67 89", "444 0 123"])
    func rejects(text: String) {
        #expect(PhoneNumber(text) == nil)
    }

    /// The regulator writes its own number like the first one, and PTT like the last one but with a landline.
    @Test(arguments: [
        "+90 (0532) 123 45 67", "+90 (0) 532 123 45 67", "+90 0532 123 45 67", "+9005321234567", "90 (0532) 123 45 67", "9005321234567",
        "0090 (0532) 123 45 67", "009005321234567", "(+90) 532 123 45 67", "(+90) 0532 123 45 67", "( +90 532 ) 123 45 67",
        "(+90 532) 123 45 67",
    ])
    func acceptsAZeroAfterTheCountryCodeAndAPlusInParentheses(text: String) {
        #expect(PhoneNumber(text)?.rawValue == "5321234567")
        let landline = text.replacingOccurrences(of: "532", with: "312").replacingOccurrences(of: "123", with: "345")
        #expect(PhoneNumber(landline)?.rawValue == "3123454567")
    }

    @Test(arguments: [
        // A digit too few or too many, or a second zero.
        ("+90 (0532) 123 45 6", .unknownCode), ("+90 (0532) 123 45 678", .invalidLength), ("+90 00532 123 45 67", .invalidLength),
        ("90 0532 123 45 678", .invalidLength), ("0090 0532 123 45 678", .invalidLength), ("(+90 532) 123 45 6", .invalidLength),
        // The zero before the country code, and the country code twice.
        ("0 90 532 123 45 67", .invalidLength), ("+90 90 532 123 45 67", .invalidLength), ("+0090 532 123 45 67", .invalidPrefix),
        // Other countries, also with a zero after their code.
        ("(+1 532) 123 45 67", .invalidPrefix), ("(+49) 0532 1234567", .invalidPrefix), ("+(1) 532 123 45 67", .invalidPrefix),
        // A plus anywhere else.
        ("0(+90 532) 123 45 67", .invalidCharacters), ("(+90 +532) 123 45 67", .invalidCharacters), ("(++90 532) 123 45 67", .invalidCharacters),
        ("-+90 532 123 45 67", .invalidCharacters), ("532 123 45 67 (+90)", .invalidCharacters),
        // The other rules still count.
        ("+90 (0213) 345 67 89", .unknownCode), ("(+90 212) 145 67 89", .invalidFormat), ("+90 (0632) 123 45 67", .unknownCode),
        ("(+", .invalidPrefix), ("(", .invalidLength),
    ] as [(String, ValidationError)])
    func refusesWrongCountryCodesAndZeros(text: String, error: ValidationError) {
        #expect(throws: error) { try PhoneNumber(validating: text) }
    }

    /// 900 is a code of its own, so 90 and a 0 can only be read as a prefix when there are 13 digits.
    @Test func numbersThatStartWith900() {
        #expect(PhoneNumber("900 123 45 67")?.formatted == "0900 123 45 67")
        #expect(PhoneNumber("0900 123 45 67")?.formatted == "0900 123 45 67")
        #expect(PhoneNumber("+90 (0900) 123 45 67")?.formatted == "0900 123 45 67")
        #expect(PhoneNumber("900 123 45 678") == nil)
        #expect(PhoneNumber("900 123 45 67 89") == nil)
    }

    /// The codes BTK's numbering plan lists, and no others.
    @Test func acceptsOnlyTheListedNonGeographicCodes() {
        let accepted = (800...999).filter { PhoneNumber("\($0)1234567") != nil }
        #expect(accepted == [800, 811, 822, 850, 888, 898, 900])
        #expect(accepted.allSatisfy { PhoneNumber("\($0)1234567")?.kind == .nonGeographic })
        #expect(PhoneNumber("8230000000") == nil)
        #expect(PhoneNumber("9990000000") == nil)
    }

    @Test func formats() throws {
        let number = try #require(PhoneNumber("5321234567"))
        #expect(number.formatted == "0532 123 45 67")
        #expect(number.internationalFormatted == "+90 532 123 45 67")
        #expect(number.e164 == "+905321234567")
        #expect(number.masked == "0532 *** ** 67")
        // Printed in full, unlike an identity number or an IBAN.
        #expect(number.description == "0532 123 45 67")
    }

    @Test func keepsAPrefixThatIsPartOfTheNumber() {
        // Starts with 90 but already has 10 digits, so the 90 isn't the country code.
        #expect(PhoneNumber("9001234567")?.rawValue == "9001234567")
        #expect(PhoneNumber("+90 900 123 45 67")?.rawValue == "9001234567")
    }

    @Test func mobileNumbersCanStartWithZeroOrOne() {
        #expect(PhoneNumber("0501 012 34 56")?.kind == .mobile)
        #expect(PhoneNumber("0532 112 34 56")?.kind == .mobile)
    }

    @Test func knowsTheKind() {
        #expect(PhoneNumber("0532 123 45 67")?.kind == .mobile)
        #expect(PhoneNumber("0216 345 67 89")?.kind == .landline)
        #expect(PhoneNumber("0392 345 67 89")?.kind == .landline)
        #expect(PhoneNumber("0512 123 45 67")?.kind == .nonGeographic)
        #expect(PhoneNumber("0592 123 45 67")?.kind == .nonGeographic)
        #expect(PhoneNumber("0850 123 45 67")?.kind == .nonGeographic)
    }

    /// 512, 570 to 575 and 594 are in BTK's plan, and 592 is in the regulation.
    @Test func codesThatStartWith5ButArentMobile() {
        let codes = (500...599).filter { PhoneNumber("\($0)1234567")?.kind == .nonGeographic }
        #expect(codes == [512, 570, 571, 572, 573, 574, 575, 592, 594])
        #expect((500...599).allSatisfy { PhoneNumber("\($0)1234567") != nil })
    }
}

@Suite struct LicensePlateTests {
    @Test(arguments: ["34 A 1234", "34 A 12345", "34 AB 123", "34 AB 1234", "34 ABC 12", "34 ABC 123"])
    func acceptsEveryLayout(text: String) {
        #expect(LicensePlate(text)?.formatted == text)
    }

    @Test(arguments: ["", "34", "34 123", "34 A 123", "34 AB 12", "34 ABC 1234", "34 ABCD 12", "00 AB 123", "82 AB 123", "34 QA 123", "34 AW 123", "34 XB 123", "34 ÇA 123", "34 AB 000", "+3 AB 123", "34 AB 12A", "3A AB 123"])
    func rejects(text: String) {
        #expect(LicensePlate(text) == nil)
    }

    @Test(arguments: ["34ik123", "34 ık 123", "34-İK-123", "34 IK 123"])
    func readsEveryKindOfI(text: String) {
        #expect(LicensePlate(text)?.rawValue == "34IK123")
    }

    @Test func knowsTheProvince() {
        #expect(Province.all.count == 81)
        #expect(Set(Province.all.map(\.name)).count == 81)
        #expect(LicensePlate("01 AB 123")?.province.name == "Adana")
        #expect(LicensePlate("06 AB 123")?.province.name == "Ankara")
        #expect(LicensePlate("34 AB 123")?.province.name == "İstanbul")
        #expect(LicensePlate("35 AB 123")?.province.name == "İzmir")
        #expect(LicensePlate("81 AB 123")?.province.name == "Düzce")
    }
}

@Suite struct TurkishTextTests {
    @Test func changesCase() {
        #expect("ışık istanbul".turkishUppercased() == "IŞIK İSTANBUL")
        #expect("IŞIK İSTANBUL".turkishLowercased() == "ışık istanbul")
        // The lowercase result has a plain i, not an i followed by a combining dot.
        #expect("İ".turkishLowercased().unicodeScalars.count == 1)
    }

    @Test(arguments: ["istanbul", "Istanbul", "ISTANBUL", "İstanbul", "İSTANBUL", "ıstanbul"])
    func searchFindsEverySpelling(text: String) {
        #expect(text.turkishSearchKey() == "istanbul")
    }

    @Test func searchIgnoresTurkishLetters() {
        #expect("Çağrı Öğüş".turkishSearchKey() == "cagri ogus")
    }
}
