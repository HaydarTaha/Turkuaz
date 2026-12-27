import Foundation
import Testing
import Turkuaz

@Suite struct PostalCodeTests {
    @Test func keepsTheLeadingZero() throws {
        let code = try #require(PostalCode("01010"))
        #expect(code.rawValue == "01010")
        #expect("\(code)" == "01010")
        #expect(code.province.name == "Adana")
        #expect(PostalCode(" 34 710 ")?.province.name == "İstanbul")
    }

    @Test(arguments: [
        ("3471O", .invalidCharacters), ("٣٤٧١٠", .invalidCharacters), ("", .invalidLength), ("1010", .invalidLength),
        ("347100", .invalidLength), ("06050-01", .invalidLength), ("00100", .unknownCode), ("82000", .unknownCode), ("99010", .unknownCode),
    ] as [(String, ValidationError)])
    func rejectsOthers(text: String, error: ValidationError) {
        #expect(throws: error) { try PostalCode(validating: text) }
        #expect(PostalCode(text) == nil)
        #expect(PostalCode(rawValue: text) == nil)
    }

    @Test func isStoredAsText() throws {
        let code = try #require(PostalCode("01010"))
        #expect(String(decoding: try JSONEncoder().encode([code]), as: UTF8.self) == #"["01010"]"#)
        #expect(try JSONDecoder().decode([PostalCode].self, from: Data(#"["01010"]"#.utf8)) == [code])
        // A number has already lost its zero.
        for json in ["[1010]", #"["1010"]"#, #"["82000"]"#] {
            #expect(throws: DecodingError.self) { try JSONDecoder().decode([PostalCode].self, from: Data(json.utf8)) }
        }
    }
}

@Suite struct AddressTests {
    let kadikoy = District(name: "Kadıköy", in: Province(plateCode: 34)!)!

    var full: TurkishAddress {
        TurkishAddress(
            district: kadikoy, neighborhood: "Örnek Mah.", street: "Deneme Cad.", building: "Turkuaz Apt.", number: "28/A", unit: "5",
            postalCode: PostalCode("34000"))
    }

    @Test func formatsTheWayThePostAsks() {
        #expect(full.formatted == "Örnek Mah.\nDeneme Cad. Turkuaz Apt. No: 28/A Daire: 5\n34000 Kadıköy/İstanbul")
        #expect(full.singleLineFormatted == "Örnek Mah. Deneme Cad. Turkuaz Apt. No: 28/A Daire: 5 34000 Kadıköy/İstanbul")
        #expect(full.province.name == "İstanbul")
    }

    @Test func leavesOutWhatIsMissing() {
        #expect(TurkishAddress(district: kadikoy).formatted == "Kadıköy/İstanbul")
        #expect(TurkishAddress(district: kadikoy, neighborhood: "Örnek Köyü", number: "7").formatted == "Örnek Köyü\nNo: 7\nKadıköy/İstanbul")
        #expect(TurkishAddress(district: kadikoy, postalCode: PostalCode("34000")).singleLineFormatted == "34000 Kadıköy/İstanbul")
    }

    /// A line break inside a part would add a line to the address.
    @Test func cleansSpacesAndLineBreaks() {
        let messy = TurkishAddress(district: kadikoy, neighborhood: "  Örnek \r\n Mah.\u{2028}", street: "\n\t ", unit: "")
        #expect(messy == TurkishAddress(district: kadikoy, neighborhood: "Örnek Mah."))
        #expect(messy.street == nil && messy.unit == nil)
        #expect(messy.formatted == "Örnek Mah.\nKadıköy/İstanbul")
    }

    @Test func printingShowsOnlyTheDistrict() {
        #expect("\(full)" == "Kadıköy/İstanbul")
        #expect(String(reflecting: full) == "Kadıköy/İstanbul")
        #expect("\([full])" == "[Kadıköy/İstanbul]")
    }

    @Test func isStoredByPart() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let json = #"{"building":"Turkuaz Apt.","district":{"name":"Kadıköy","province":34},"neighborhood":"Örnek Mah.","number":"28/A","postalCode":"34000","street":"Deneme Cad.","unit":"5"}"#
        #expect(String(decoding: try encoder.encode(full), as: UTF8.self) == json)
        #expect(try JSONDecoder().decode(TurkishAddress.self, from: Data(json.utf8)) == full)
        let short = #"{"district":{"name":"Kadıköy","province":34}}"#
        #expect(String(decoding: try encoder.encode(TurkishAddress(district: kadikoy)), as: UTF8.self) == short)
        #expect(try JSONDecoder().decode(TurkishAddress.self, from: Data(short.utf8)) == TurkishAddress(district: kadikoy))
    }

    @Test func decodingCleansAndChecksToo() throws {
        let messy = #"{"district":{"name":"kadikoy","province":34},"street":" Deneme\nCad. ","unit":" "}"#
        #expect(try JSONDecoder().decode(TurkishAddress.self, from: Data(messy.utf8)) == TurkishAddress(district: kadikoy, street: "Deneme Cad."))
        for json in [
            #"{"street":"Deneme Cad."}"#, #"{"district":{"name":"Kadıköy","province":6}}"#,
            #"{"district":{"name":"Kadıköy","province":34},"postalCode":"3400"}"#,
        ] {
            #expect(throws: DecodingError.self) { try JSONDecoder().decode(TurkishAddress.self, from: Data(json.utf8)) }
        }
    }
}
