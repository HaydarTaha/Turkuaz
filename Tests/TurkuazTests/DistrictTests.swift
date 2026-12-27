import Foundation
import Testing
import Turkuaz

@Suite struct DistrictValueTests {
    let istanbul = Province(plateCode: 34)!

    @Test func listsEveryDistrictOnce() {
        #expect(District.all.count == 973)
        #expect(Set(District.all).count == 973)
        for province in Province.all {
            #expect(District.all(in: province).map(\.name) == province.districts)
            #expect(District.all(in: province).allSatisfy { $0.province == province })
        }
    }

    @Test func findsEveryDistrictByName() {
        for district in District.all {
            let name = district.name
            for text in [name, name.turkishUppercased(), name.turkishSearchKey(), name.decomposedStringWithCanonicalMapping, " \(name)\n"] {
                #expect(District(name: text, in: district.province) == district, "\(text)")
            }
        }
    }

    @Test(arguments: ["", " ", "Kadı", "Çankaya", "Merkez", "Kadıköy ilçesi", "Eyüp", "Kadı\u{200B}köy"])
    func rejectsNamesFromElsewhere(text: String) {
        #expect(District(name: text, in: istanbul) == nil)
    }

    /// Ereğli is in Konya and in Zonguldak.
    @Test func sameNameInTwoProvincesIsTwoDistricts() throws {
        let both = District.all(named: "EREĞLİ")
        #expect(both.map(\.province.name) == ["Konya", "Zonguldak"])
        #expect(both.map(\.name) == ["Ereğli", "Ereğli"])
        #expect(both[0] != both[1])
        #expect(District.all(named: "Merkez").count == 51)
        #expect(District.all(named: "kadikoy") == [District(name: "Kadıköy", in: istanbul)])
        #expect(District.all(named: "Nowhere").isEmpty)
    }

    @Test func worksWithPlates() throws {
        let plate = try #require(LicensePlate("06 AB 123"))
        let province = try #require(Province(plateCode: plate.provinceCode))
        #expect(District(name: "Çankaya", in: province)?.description == "Çankaya/Ankara")
    }

    @Test func isStoredWithItsProvince() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let district = try #require(District(name: "kadikoy", in: istanbul))
        let json = #"{"name":"Kadıköy","province":34}"#
        #expect(String(decoding: try encoder.encode(district), as: UTF8.self) == json)
        for district in District.all {
            #expect(try JSONDecoder().decode(District.self, from: encoder.encode(district)) == district)
        }
    }

    @Test(arguments: [
        #"{"name":"Kadıköy","province":6}"#, #"{"name":"Kadıköy","province":82}"#, #"{"name":"","province":34}"#,
        #"{"name":"Kadıköy"}"#, #"{"province":34}"#, #""Kadıköy""#,
    ])
    func refusesToDecodeOthers(json: String) {
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(District.self, from: Data(json.utf8)) }
    }

    @Test func decodingErrorNamesTheKeyButNotTheValue() {
        do {
            _ = try JSONDecoder().decode(District.self, from: Data(#"{"name":"Secret street 5","province":34}"#.utf8))
            Issue.record("decoded an unknown name")
        } catch DecodingError.dataCorrupted(let context) {
            #expect(context.codingPath.map(\.stringValue) == ["name"])
            #expect(!"\(context)".contains("Secret"))
        } catch {
            Issue.record("\(error)")
        }
    }
}
