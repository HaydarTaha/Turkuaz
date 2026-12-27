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
        ("", .invalidFormat), ("3", .invalidFormat), ("34", .invalidFormat), ("3A AB 123", .invalidFormat), ("34 ABC 1234", .invalidFormat),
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

    @Test func veryLongInputIsRejected() {
        let long = String(repeating: "9", count: 100_000)
        #expect(TCKN(long) == nil && VKN(long) == nil && TurkishIBAN("TR" + long) == nil && PhoneNumber(long) == nil && LicensePlate("34A" + long) == nil)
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
