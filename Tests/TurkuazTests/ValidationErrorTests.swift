import Foundation
import Testing
import Turkuaz

@Suite struct ValidationErrorTests {
    @Test(arguments: [
        ("1000000014a", .invalidCharacters), ("١٠٠٠٠٠٠٠١٤٦", .invalidCharacters), ("", .invalidLength), ("1000000014", .invalidLength),
        ("01000000146", .invalidPrefix), ("10000000147", .invalidChecksum), ("11111111111", .invalidChecksum),
    ] as [(String, ValidationError)])
    func identityNumbers(text: String, error: ValidationError) {
        #expect(throws: error) { try TCKN(validating: text) }
    }

    @Test(arguments: [("123456789O", .invalidCharacters), ("", .invalidLength), ("12345678901", .invalidLength), ("1234567891", .invalidChecksum)]
        as [(String, ValidationError)])
    func taxNumbers(text: String, error: ValidationError) {
        #expect(throws: error) { try VKN(validating: text) }
    }

    @Test(arguments: [
        ("TR33-0006-1005-1978-6457-8413-26", .invalidCharacters), ("TR33000A10051978645784132600", .invalidLength),
        ("TR33000A100519786457841326", .invalidCharacters), ("", .invalidLength), ("T", .invalidLength), ("TR33", .invalidLength),
        ("DE89370400440532013000", .invalidPrefix), ("330006100519786457841326", .invalidPrefix),
        ("TR330006110519786457841326", .invalidFormat), ("TR340006100519786457841326", .invalidChecksum),
        ("TR990006100000000000000044", .invalidChecksum),
    ] as [(String, ValidationError)])
    func ibans(text: String, error: ValidationError) {
        #expect(throws: error) { try TurkishIBAN(validating: text) }
    }

    @Test(arguments: [
        ("0532 123 45 6x", .invalidCharacters), ("+1 532 123 4567", .invalidPrefix), ("", .invalidLength), ("112", .invalidLength),
        ("444 0 123", .invalidLength), ("0213 345 67 89", .unknownCode), ("0823 123 45 67", .unknownCode), ("0632 123 45 67", .unknownCode),
        ("0212 145 67 89", .invalidFormat),
    ] as [(String, ValidationError)])
    func phoneNumbers(text: String, error: ValidationError) {
        #expect(throws: error) { try PhoneNumber(validating: text) }
    }

    @Test(arguments: [
        ("34 ÇA 123", .invalidCharacters), ("34 AW 123", .invalidCharacters), ("82 AB 123", .unknownCode), ("00 AB 123", .unknownCode),
        ("", .invalidLength), (" - ", .invalidLength), ("3", .invalidFormat), ("34", .invalidFormat), ("3A AB 123", .invalidFormat), ("34 ABC 1234", .invalidFormat),
        ("34 AB 12A", .invalidFormat), ("34 AB 000", .invalidFormat),
    ] as [(String, ValidationError)])
    func licensePlates(text: String, error: ValidationError) {
        #expect(throws: error) { try LicensePlate(validating: text) }
    }

    @Test(arguments: [Int.min, 0, 82, .max])
    func provinces(plateCode: Int) {
        #expect(throws: ValidationError.unknownCode) { try Province(validating: plateCode) }
    }

    @Test func validValuesDontThrow() throws {
        #expect(try TCKN(validating: "100 000 001 46") == TCKN("10000000146"))
        #expect(try VKN(validating: "1234567890") == VKN("1234567890"))
        #expect(try TurkishIBAN(validating: "tr33 0006 1005 1978 6457 8413 26") == TurkishIBAN("TR330006100519786457841326"))
        #expect(try PhoneNumber(validating: "+90 (532) 123 45 67") == PhoneNumber("5321234567"))
        #expect(try LicensePlate(validating: "34abc123") == LicensePlate("34 ABC 123"))
        #expect(try Province(validating: 34).name == "İstanbul")
    }

    /// A mark on top of a digit or letter makes one character that still sorts between 0 and 9 or A and Z.
    @Test(arguments: ["34 ABC 12\u{301}3", "34 B\u{301}C 123", "3\u{301}4 ABC 123"])
    func platesHaveNoCombiningMarks(text: String) {
        #expect(LicensePlate(text) == nil)
        #expect(throws: ValidationError.invalidCharacters) { try LicensePlate(validating: text) }
    }

    /// Copied text often has these around it.
    @Test(arguments: ["\n", "\r\n", " \n ", "\t", "\u{A0}", "\u{202F}", "\u{2028}"])
    func spacesAndLineBreaksAroundAValue(space: String) throws {
        func around(_ text: String) -> [String] { [text + space, space + text, space + text + space] }
        for text in around("10000000146") { #expect(try TCKN(validating: text).rawValue == "10000000146") }
        for text in around("1234567890") { #expect(try VKN(validating: text).rawValue == "1234567890") }
        for text in around("TR330006100519786457841326") {
            #expect(try TurkishIBAN(validating: text).rawValue == "TR330006100519786457841326")
        }
        for text in around("+90 532 123 45 67") + around("(0532) 123 45 67") {
            #expect(try PhoneNumber(validating: text).rawValue == "5321234567")
        }
        for text in around("34 ABC 123") { #expect(try LicensePlate(validating: text).rawValue == "34ABC123") }
        for text in around("34710") { #expect(try PostalCode(validating: text).rawValue == "34710") }
        for text in around("1.250,50 TL") + around("₺1.250,50") { #expect(try TurkishMoney(validating: text).kurus == 125_050) }
        for text in around("Kadıköy") { #expect(District(name: text, in: try Province(validating: 34)) != nil) }
        for text in around("İstanbul") { #expect(Province(name: text)?.plateCode == 34) }
        // A stored day has one way of writing it.
        for text in around("2026-10-29") { #expect(TurkishDate(text) == nil) }
    }

    /// A line break in the middle can mean two values, so it stays an error.
    @Test(arguments: ["\n", "\r\n", "\t"])
    func lineBreaksInsideAValue(space: String) {
        #expect(throws: ValidationError.invalidCharacters) { try TCKN(validating: "100000\(space)00146") }
        #expect(throws: ValidationError.invalidCharacters) { try VKN(validating: "12345\(space)67890") }
        #expect(throws: ValidationError.invalidCharacters) { try TurkishIBAN(validating: "TR3300061005\(space)19786457841326") }
        #expect(throws: ValidationError.invalidCharacters) { try PhoneNumber(validating: "0532\(space)1234567") }
        #expect(throws: ValidationError.invalidCharacters) { try LicensePlate(validating: "34\(space)ABC123") }
        #expect(throws: ValidationError.invalidCharacters) { try PostalCode(validating: "34\(space)710") }
        #expect(throws: ValidationError.invalidCharacters) { try TurkishMoney(validating: "1.250\(space)TL") }
    }

    @Test(arguments: ["", " ", "\n", " \r\n\t"])
    func nothingToRead(text: String) {
        #expect(throws: ValidationError.invalidLength) { try TCKN(validating: text) }
        #expect(throws: ValidationError.invalidLength) { try VKN(validating: text) }
        #expect(throws: ValidationError.invalidLength) { try TurkishIBAN(validating: text) }
        #expect(throws: ValidationError.invalidLength) { try PhoneNumber(validating: text) }
        #expect(throws: ValidationError.invalidLength) { try LicensePlate(validating: text) }
        #expect(throws: ValidationError.invalidLength) { try PostalCode(validating: text) }
        #expect(throws: ValidationError.invalidLength) { try TurkishMoney(validating: text) }
    }

    /// The accent belongs to the space, so this isn't only a space.
    @Test func aSpaceWithAnAccentIsNoSpace() {
        #expect(throws: ValidationError.invalidCharacters) { try TCKN(validating: "10000000146 \u{301}") }
        #expect(throws: ValidationError.invalidCharacters) { try TCKN(validating: " \u{301}10000000146") }
    }

    @Test func veryLongInputIsRejected() {
        let long = String(repeating: "9", count: 100_000)
        #expect(TCKN(long) == nil && VKN(long) == nil && TurkishIBAN("TR" + long) == nil && PhoneNumber(long) == nil && LicensePlate("34A" + long) == nil)
        let spaces = String(repeating: "\n", count: 100_000)
        #expect(TCKN(spaces + "1" + spaces) == nil && TCKN(spaces + "10000000146" + spaces) != nil)
    }
}

@Suite struct DecodingErrorTests {
    /// Decodes an invalid value and returns everything the error says.
    func message<Value: Decodable>(_ type: Value.Type, _ json: String) throws -> String {
        do {
            _ = try JSONDecoder().decode([String: Value].self, from: Data(#"{"field":\#(json)}"#.utf8))
        } catch let error as DecodingError {
            guard case .dataCorrupted(let context) = error else { throw error }
            #expect(context.codingPath.map(\.stringValue) == ["field"])
            #expect(context.underlyingError is ValidationError)
            return "\(error) \(String(reflecting: error)) \(error.localizedDescription) \(context.debugDescription)"
        }
        Issue.record("\(type) decoded an invalid value")
        return ""
    }

    /// The standard library's own message has the whole value in it, which would put it in logs.
    @Test func neverContainsTheValue() throws {
        #expect(try !message(TCKN.self, #""10000000147""#).contains("10000000147"))
        #expect(try !message(VKN.self, #""1234567891""#).contains("1234567891"))
        #expect(try !message(TurkishIBAN.self, #""TR340006100519786457841326""#).contains("0519786457841326"))
        #expect(try !message(PhoneNumber.self, #""02133456789""#).contains("3456789"))
        #expect(try !message(LicensePlate.self, #""82AB123""#).contains("AB123"))
        #expect(try !message(Province.self, "8282").contains("8282"))
    }

    /// The table in the guide.
    @Test func hasAnUnderlyingErrorOnlyForABrokenRule() {
        func problem<Value: Decodable>(_ type: Value.Type, _ json: String) -> String {
            do {
                _ = try JSONDecoder().decode([String: Value].self, from: Data(#"{"field":\#(json)}"#.utf8))
                return "none"
            } catch let error as DecodingError {
                let (kind, context) = switch error {
                case .dataCorrupted(let context): ("dataCorrupted", context)
                case .typeMismatch(_, let context): ("typeMismatch", context)
                case .valueNotFound(_, let context): ("valueNotFound", context)
                case .keyNotFound(_, let context): ("keyNotFound", context)
                @unknown default: ("unknown", DecodingError.Context(codingPath: [], debugDescription: ""))
                }
                let reason = (context.underlyingError as? ValidationError).map { "\($0)" }
                return ([kind, reason] + context.codingPath.dropFirst().map(\.stringValue)).compactMap { $0 }.joined(separator: " ")
            } catch { return "\(error)" }
        }
        #expect(problem(TCKN.self, #""10000000147""#) == "dataCorrupted invalidChecksum")
        #expect(problem(Province.self, "82") == "dataCorrupted unknownCode")
        for json in ["1.25", "99999999999999999999"] {
            #expect(problem(TurkishMoney.self, json) == "dataCorrupted")
            #expect(problem(Province.self, json) == "dataCorrupted")
        }
        for json in [#""5""#, "{}", "[]", "true"] {
            #expect(problem(TurkishMoney.self, json) == "typeMismatch")
            #expect(problem(Province.self, json) == "typeMismatch")
        }
        #expect(problem(PhoneNumber.self, "5321234567") == "typeMismatch")
        #expect(problem(TurkishDate.self, "20261029") == "typeMismatch")
        #expect(problem(TurkishMoney.self, "null") == "valueNotFound")

        #expect(problem(District.self, #"{"province":34,"name":"Yok"}"#) == "dataCorrupted name")
        #expect(problem(District.self, #"{"province":82,"name":"Yok"}"#) == "dataCorrupted unknownCode province")
        #expect(problem(District.self, #"{"province":1.5,"name":"Yok"}"#) == "dataCorrupted province")
        #expect(problem(District.self, #"{"province":34}"#) == "keyNotFound")

        let district = #""district":{"province":34,"name":"Kadıköy"}"#
        #expect(problem(TurkishAddress.self, "{\(district)}") == "none")
        #expect(problem(TurkishAddress.self, #"{\#(district),"postalCode":"34"}"#) == "dataCorrupted invalidLength postalCode")
        #expect(problem(TurkishAddress.self, #"{\#(district),"postalCode":34710}"#) == "typeMismatch postalCode")
        #expect(problem(TurkishAddress.self, #"{"district":{"province":34,"name":"Yok"}}"#) == "dataCorrupted district name")
        #expect(problem(TurkishAddress.self, #"{"street":"Deneme Cad."}"#) == "keyNotFound")
    }

    @Test func saysWhatIsWrong() throws {
        #expect(try message(TCKN.self, #""10000000147""#).contains("Invalid TCKN: invalidChecksum"))
    }
}

/// Values that apps saved with 0.2.1 have to stay readable, and have to be written the same way.
@Suite struct SavedValueTests {
    struct Saved: Codable {
        var tckn: [TCKN], vkn: [VKN], iban: [TurkishIBAN], phone: [PhoneNumber], plate: [LicensePlate], province: [Province]
    }

    /// Written by version 0.2.1.
    let json = #"{"iban":["TR330006100519786457841326","TR26000610ABCD5678901234XY"],"phone":["5321234567","2163456789","8501234567","5921234567"],"plate":["34ABC123","06IK1234","81A12345"],"province":[1,34,81],"tckn":["10000000146","10000000146","19090909018"],"vkn":["1234567890","0000000001"]}"#

    @Test func readsAndWritesTheSameJSON() throws {
        let saved = try JSONDecoder().decode(Saved.self, from: Data(json.utf8))
        #expect(saved.phone.map(\.kind) == [.mobile, .landline, .nonGeographic, .nonGeographic])
        #expect(saved.plate.map(\.formatted) == ["34 ABC 123", "06 IK 1234", "81 A 12345"])
        #expect(saved.province.map(\.name) == ["Adana", "İstanbul", "Düzce"])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        #expect(String(decoding: try encoder.encode(saved), as: UTF8.self) == json)
    }
}
