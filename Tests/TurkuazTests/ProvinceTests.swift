import Foundation
import Testing
@testable import Turkuaz

@Suite struct ProvinceTests {
    @Test func listsAllProvincesInPlateOrder() {
        #expect(Province.all.count == 81)
        #expect(Province.all.map(\.plateCode) == Array(1...81))
        #expect(Province.all.first?.name == "Adana")
        #expect(Province.all.last?.name == "Düzce")
    }

    @Test func findsByPlateCode() {
        #expect(Province(plateCode: 34)?.name == "İstanbul")
        #expect(Province(plateCode: 1)?.name == "Adana")
        for code in [Int.min, -1, 0, 82, .max] {
            #expect(Province(plateCode: code) == nil)
        }
    }

    @Test func findsEveryProvinceByName() {
        for province in Province.all {
            #expect(Province(name: province.name) == province)
            #expect(Province(name: province.name.turkishUppercased()) == province)
            #expect(Province(name: province.name.turkishSearchKey()) == province)
            // Some sources split a letter and its mark into two characters.
            #expect(Province(name: province.name.decomposedStringWithCanonicalMapping) == province)
        }
    }

    @Test(arguments: ["istanbul", "Istanbul", "ISTANBUL", "İSTANBUL", " İstanbul\n"])
    func nameIgnoresCaseAndTurkishLetters(text: String) {
        #expect(Province(name: text)?.plateCode == 34)
    }

    @Test(arguments: ["", " ", "34", "Kadıköy", "Urfa", "İstanbul ili", "Istan bul"])
    func rejectsOtherNames(text: String) {
        #expect(Province(name: text) == nil)
    }

    @Test func agreesWithLicensePlates() throws {
        for province in Province.all {
            let code = province.plateCode < 10 ? "0\(province.plateCode)" : "\(province.plateCode)"
            let plate = try #require(LicensePlate("\(code) AB 123"))
            #expect(plate.province == province && plate.provinceCode == province.plateCode)
        }
    }

    /// Deprecated, but it has to keep working until 2.0.
    @available(*, deprecated)
    @Test func theOldListOfNamesStillWorks() {
        #expect(LicensePlate.provinces == Province.all.map(\.name))
    }

    @Test func isStoredAsThePlateCode() throws {
        let data = try JSONEncoder().encode([Province(plateCode: 34)])
        #expect(String(decoding: data, as: UTF8.self) == "[34]")
        #expect(try JSONDecoder().decode([Province].self, from: data).first?.name == "İstanbul")
    }

    /// `Int.min` once crashed instead of throwing.
    @Test(arguments: ["82", "0", "-1", "\(Int.min)", "\(Int.max)"])
    func refusesToDecodeOtherNumbers(code: String) {
        #expect(throws: DecodingError.self) { try JSONDecoder().decode([Province].self, from: Data("[\(code)]".utf8)) }
    }
}

@Suite struct DistrictTests {
    /// The provinces with a metropolitan municipality. They have no central district.
    let metropolitan: Set = [
        1, 6, 7, 9, 10, 16, 20, 21, 25, 26, 27, 31, 33, 34, 35, 38, 41, 42, 44, 45, 46, 47, 48, 52, 54, 55, 59, 61, 63, 65,
    ]

    @Test func hasEveryDistrict() {
        #expect(Province.districtNames.count == 81)
        // 922 districts with a governor of their own, and 51 central ones.
        #expect(Province.all.map(\.districts.count).reduce(0, +) == 973)
        #expect(Province(plateCode: 34)?.districts.count == 39)
        #expect(Province(plateCode: 6)?.districts.count == 25)
        #expect(Province(plateCode: 69)?.districts == ["Aydıntepe", "Demirözü", "Merkez"])
    }

    @Test func onlyOtherProvincesHaveACentralDistrict() {
        for province in Province.all {
            #expect(province.districts.contains("Merkez") != metropolitan.contains(province.plateCode), "\(province)")
        }
    }

    @Test func isCleanAndInTurkishOrder() {
        let alphabet = Array("0123456789 abcçdefgğhıijklmnoöprsştuüvyz")
        for province in Province.all {
            let keys = province.districts.map { name in name.turkishLowercased().map { alphabet.firstIndex(of: $0) ?? -1 } }
            #expect(!keys.joined().contains(-1), "\(province) has a character that isn't Turkish")
            #expect(zip(keys, keys.dropFirst()).allSatisfy { $0.lexicographicallyPrecedes($1) }, "\(province) is out of order or repeats a name")
            for name in province.districts {
                #expect(name.first?.isLowercase == false && name == name.trimmingCharacters(in: .whitespaces), "\(name)")
            }
        }
    }

    /// The official table has typos and old names. These are the corrected ones.
    @Test(arguments: [
        (3, "Sultandağı", "Sultanbağı"), (4, "Doğubayazıt", "Doğubeyazıt"), (6, "Kahramankazan", "Kazan"), (11, "Bozüyük", "Bozhüyük"),
        (27, "İslahiye", "Islahiye"), (27, "Şehitkamil", "Şehitkâmil"), (34, "Eyüpsultan", "Eyüp"), (34, "Kağıthane", "Kâğıthane"),
        (56, "Tillo", "Aydınlar"), (62, "Nazımiye", "Nazimiye"), (70, "Kazımkarabekir", "Kâzımkarabekir"), (71, "Bahşılı", "Bahşili"),
    ])
    func usesTheCurrentName(code: Int, current: String, old: String) throws {
        let districts = try #require(Province(plateCode: code)).districts
        #expect(districts.contains(current))
        #expect(!districts.contains(old))
    }
}
