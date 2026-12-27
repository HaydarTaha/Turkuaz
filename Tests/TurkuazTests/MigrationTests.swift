import Foundation
import Testing
import Turkuaz

/// Values that apps saved with older versions. Each text is what that version really wrote.
@Suite struct MigrationTests {
    private func decode<Value: Decodable>(_ type: Value.Type, _ json: String) throws -> Value {
        try JSONDecoder().decode([String: Value].self, from: Data(#"{"value":\#(json)}"#.utf8))["value"].unwrapped()
    }

    @Test func stillOpens() throws {
        // Written by 0.1.0
        #expect(try decode(TCKN.self, #""10000000146""#).rawValue == "10000000146")
        #expect(try decode(VKN.self, #""1234567890""#).rawValue == "1234567890")
        #expect(try decode(TurkishIBAN.self, #""TR330006100519786457841326""#).bankCode == "00061")
        #expect(try decode(PhoneNumber.self, #""5321234567""#).kind == .mobile)
        #expect(try decode(LicensePlate.self, #""34ABC123""#).formatted == "34 ABC 123")
        // Written by 0.2.0
        #expect(try decode(Province.self, "34").name == "İstanbul")
        // Written by 0.4.0
        #expect(try decode(PostalCode.self, #""34000""#).province.plateCode == 34)
        #expect(try decode(TurkishAddress.self, #"{"district":{"name":"Kadıköy","province":34},"number":"28\/A","postalCode":"34000"}"#).number == "28/A")
        // Written by 0.5.0 and 0.6.0
        #expect(try decode(TurkishMoney.self, "125050").formatted == "₺1.250,50")
        #expect(try decode(TurkishDate.self, #""2026-10-29""#).month == 10)
    }

    /// The three rules that were corrected. `Docs/MIGRATION.md` lists them.
    @Test func noLongerOpens() {
        // 0.1.0 and 0.1.1 accepted any reserved digit.
        #expect(message(TurkishIBAN.self, #""TR021880771992146640848368""#).contains("invalidFormat"))
        // Up to 0.2.0, check digits that are never given out.
        #expect(message(TurkishIBAN.self, #""TR005998909524928780307801""#).contains("invalidChecksum"))
        // Up to 0.2.0, any code that starts with 8 or 9.
        #expect(message(PhoneNumber.self, #""9999694043""#).contains("unknownCode"))
        // Up to 0.2.1, letters and digits with an accent mark.
        #expect(message(LicensePlate.self, "\"21LR13\u{327}1\"").contains("invalidCharacters"))
    }

    private func message<Value: Decodable>(_ type: Value.Type, _ json: String) -> String {
        do {
            _ = try decode(type, json)
            return "it opened"
        } catch {
            return String(reflecting: error)
        }
    }

    /// Foundation's own message for these contains the number.
    @Test func errorsNeverContainTheNumber() {
        for json in ["98765.43", "98765432109876543210", "98765e30"] {
            for text in [message(TurkishMoney.self, json), message(Province.self, json)] {
                #expect(!text.contains("98765") && text != "it opened", "\(text)")
            }
        }
        #expect(!message(Province.self, "98765").contains("98765"))
        #expect(!message(TurkishDate.self, #""1987-02-31""#).contains("1987"))
        #expect(message(TurkishMoney.self, #""98765""#).contains("typeMismatch") && !message(TurkishMoney.self, #""98765""#).contains("98765"))
        #expect(message(TurkishMoney.self, "null") != "it opened")
    }

    /// The type from `Docs/MIGRATION.md`.
    private enum Saved<Value: RawRepresentable>: Decodable where Value.RawValue == String {
        case valid(Value)
        case invalid(String)

        init(from decoder: any Decoder) throws {
            let text = try decoder.singleValueContainer().decode(String.self)
            self = Value(rawValue: text).map(Saved.valid) ?? .invalid(text)
        }
    }

    @Test func oneBadValueDoesNotLoseTheOthers() throws {
        let json = Data("[\"34ABC123\",\"21LR13\u{327}1\",\"06AB1234\"]".utf8)
        #expect(throws: DecodingError.self) { try JSONDecoder().decode([LicensePlate].self, from: json) }
        let saved = try JSONDecoder().decode([Saved<LicensePlate>].self, from: json)
        var valid: [String] = [], invalid: [String] = []
        for plate in saved {
            switch plate {
            case .valid(let plate): valid.append(plate.formatted)
            case .invalid(let text): invalid.append(text)
            }
        }
        #expect(valid == ["34 ABC 123", "06 AB 1234"] && invalid == ["21LR13\u{327}1"])
    }
}

extension Optional {
    fileprivate func unwrapped() throws -> Wrapped { try #require(self) }
}
