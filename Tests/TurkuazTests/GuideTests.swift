import Foundation
import Testing
import Turkuaz

/// Keeps the examples in the guides and in README.tr.md true. All numbers are made up or published as examples.
@Suite struct GuideTests {
    @Test func identityNumbers() throws {
        let id = try #require(TCKN("100 000 001 46"))
        #expect(id.rawValue == "10000000146")
        #expect("\(id)" == "100********")
        #expect(TCKN("10000000147") == nil)
        #expect(TCKN("1000000014") == nil)
        #expect(TCKN("01000000146") == nil)
        #expect(TCKN("11111111111") == nil)

        #expect(VKN("123 456 7890")?.rawValue == "1234567890")
        #expect(VKN("1234567891") == nil)
        #expect(VKN("2222222222") == nil)
        #expect(VKN("1234567890")?.description == "123*******")
        #expect(VKN("1234567890")?.masked == "123*******")
    }

    @Test func districts() throws {
        let istanbul = try #require(Province(plateCode: 34))
        #expect(Province.all[33] == istanbul)
        #expect(District.all(in: istanbul).count == 39)
        #expect(District(name: "kadikoy", in: istanbul)?.description == "Kadıköy/İstanbul")
        #expect(District(name: "Çankaya", in: istanbul) == nil)
        #expect(District.all(named: "Ereğli").map(\.description) == ["Ereğli/Konya", "Ereğli/Zonguldak"])
        #expect(try JSONDecoder().decode(District.self, from: Data(#"{"province": 34, "name": "Kadıköy"}"#.utf8)).name == "Kadıköy")
    }

    @Test func addresses() throws {
        let kadikoy = try #require(District(name: "Kadıköy", in: Province(plateCode: 34)!))
        let address = TurkishAddress(
            district: kadikoy, neighborhood: "Örnek Mah.", street: "Deneme Cad.", number: "28/A", unit: "5", postalCode: PostalCode("34000"))
        #expect(address.formatted == "Örnek Mah.\nDeneme Cad. No: 28/A Daire: 5\n34000 Kadıköy/İstanbul")
        #expect(address.singleLineFormatted == "Örnek Mah. Deneme Cad. No: 28/A Daire: 5 34000 Kadıköy/İstanbul")
        #expect(address.postalCode?.province == address.province)
        #expect(PostalCode("01010")?.province.name == "Adana")
        #expect(PostalCode("1010") == nil)
        #expect(PostalCode("82000") == nil)
    }

    @Test func money() throws {
        let price = try #require(TurkishMoney("1.250,50"))
        #expect(price.kurus == 125_050)
        #expect(price.formatted == "₺1.250,50")
        #expect(price.formatted(.abbreviation) == "1.250,50 TL")
        #expect(price.words() == "bin iki yüz elli lira elli kuruş")
        #expect(price.words(joined: true) == "binikiyüzelli lira elli kuruş")
        #expect(price.multiplied(by: 3)?.formatted == "₺3.751,50")
        #expect(price == TurkishMoney(kurus: 125_050) && price == TurkishMoney(lira: 1250, kurus: 50))
        #expect(price == TurkishMoney("1250,5") && price == TurkishMoney("₺1.250,50"))
        #expect(TurkishMoney("1.250")?.kurus == 125_000)
        for text in ["1.25", "1,250.50", "1,005", "1,500"] {
            #expect(throws: ValidationError.invalidFormat) { try TurkishMoney(validating: text) }
        }
        #expect(TurkishMoney(kurus: 10).adding(TurkishMoney(kurus: 20))?.formatted == "₺0,30")
        #expect(TurkishMoney.sum([TurkishMoney(kurus: 19_990), TurkishMoney(kurus: 5_010)])?.formatted == "₺250,00")
        let rate = try #require(Decimal(string: "0.175"))
        #expect(TurkishMoney(kurus: 9_999).multiplied(by: rate, rounding: .plain)?.formatted == "₺17,50")
        #expect(TurkishMoney(decimalValue: try #require(Decimal(string: "1250.50")))?.kurus == 125_050)
        // A server that sends lira: the whole number is read as kuruş.
        func amounts(in json: String) throws -> [TurkishMoney] { try JSONDecoder().decode([TurkishMoney].self, from: Data(json.utf8)) }
        for json in ["[1250.00]", "[1250]"] {
            let decoded = try amounts(in: json)
            #expect(decoded.map(\.formatted) == ["₺12,50"])
        }
        #expect(throws: DecodingError.self) { try amounts(in: "[1250.50]") }
    }

    @Test func takesTaxOutOfAPrice() throws {
        let rate = try #require(Decimal(string: "1.2"))
        func withoutTax(_ kurus: Int64) -> TurkishMoney? { TurkishMoney(kurus: kurus).divided(by: rate, rounding: .plain) }
        #expect(withoutTax(15)?.formatted == "₺0,13")
        #expect(withoutTax(12_000)?.formatted == "₺100,00")

        // Without tax, a price is 5/6 of what it was. Whole numbers give the exact result, with a half rounded away from zero.
        func exact(_ kurus: Int64) -> Int64 {
            let (whole, rest) = kurus.magnitude.quotientAndRemainder(dividingBy: 6)
            let result = Int64(whole * 5 + (rest * 5 + 3) / 6)
            return kurus < 0 ? -result : result
        }
        let huge = (0..<1000).flatMap { [Int64.max - $0, .min + $0] }
        let wrong = (Array(-30_000...30_000) + huge).filter { withoutTax($0)?.kurus != exact($0) }
        #expect(wrong.isEmpty, "\(wrong.count) wrong, for example \(wrong.first ?? 0)")

        // The guide warns about this one: `Decimal` cuts off 1 / 1.2.
        let cutOff = Decimal(1) / rate
        #expect(TurkishMoney(kurus: 15).multiplied(by: cutOff, rounding: .plain)?.formatted == "₺0,12")
        let low = (1...30_000).filter { TurkishMoney(kurus: $0).multiplied(by: cutOff, rounding: .plain)?.kurus == exact($0) - 1 }
        #expect(low.count == 5000)
    }

    @Test func splitsAnAmount() {
        func split(_ total: TurkishMoney, into count: Int) -> [TurkishMoney] {
            guard count > 0 else { return [] }
            let (part, rest) = total.kurus.quotientAndRemainder(dividingBy: Int64(count))
            return (0..<count).map { TurkishMoney(kurus: $0 < abs(rest) ? part + rest.signum() : part) }
        }
        #expect(split(TurkishMoney(kurus: 10_000), into: 3).map(\.formatted) == ["₺33,34", "₺33,33", "₺33,33"])
        #expect(split(TurkishMoney(kurus: -1), into: 3).map(\.formatted) == ["-₺0,01", "₺0,00", "₺0,00"])
        #expect(split(TurkishMoney(kurus: 100), into: 7).map(\.kurus) == [15, 15, 14, 14, 14, 14, 14])
        #expect(split(TurkishMoney(kurus: 2), into: 5).map(\.kurus) == [1, 1, 0, 0, 0])
        #expect(split(TurkishMoney(kurus: 5), into: 0).isEmpty && split(TurkishMoney(kurus: 5), into: -3).isEmpty && split(.zero, into: .min).isEmpty)

        let limits: [Int64] = [Int64.min, Int64.min + 1, Int64.max - 1, Int64.max]
        for total in [Int64](-60...60) + limits {
            for count in Array(1...13) + [1000] {
                let parts = split(TurkishMoney(kurus: total), into: count).map(\.kurus)
                let isRight = parts.count == count && TurkishMoney.sum(parts.map(TurkishMoney.init(kurus:)))?.kurus == total
                    && parts.max()! - parts.min()! <= 1 && parts.allSatisfy { $0 == 0 || $0.signum() == total.signum() }
                #expect(isRight, "\(total) into \(count)")
            }
        }
    }

    @Test func holidays() throws {
        let republicDay = try #require(TurkishDate(year: 2026, month: 10, day: 29)), monday = try #require(TurkishDate(year: 2026, month: 11, day: 2))
        let friday = try #require(TurkishDate(year: 2026, month: 11, day: 6)), calendar = TurkishCalendar()
        #expect(try TurkishCalendar.holidays(on: republicDay).first?.name == "Cumhuriyet Bayramı")
        #expect(try !calendar.isBusinessDay(republicDay))
        #expect(try calendar.adding(businessDays: 3, to: republicDay) == TurkishDate("2026-11-03"))
        #expect(throws: TurkishCalendar.UnknownYear(year: 2028)) { try TurkishCalendar.holidays(in: 2028) }
        #expect(TurkishCalendar.coveredYears == 2025...2027)
        #expect(try calendar.businessDays(from: monday, to: friday) == 4)
        #expect(try calendar.businessDays(from: friday, to: monday) == -4)

        func businessDays(including start: TurkishDate, to end: TurkishDate) throws -> Int {
            let count = try calendar.businessDays(from: start, to: end)
            guard try calendar.isBusinessDay(start) else { return count }
            return end < start ? count - 1 : count + 1
        }
        #expect(try businessDays(including: monday, to: friday) == 5)
        #expect(try businessDays(including: friday, to: monday) == -5)
        #expect(try businessDays(including: monday, to: monday) == 1)
        // The same as looking at every day, also from and to days off.
        for (from, to) in try (0...9).flatMap({ from in try (0...9).map { try (#require(monday.adding(days: from)), #require(monday.adding(days: $0))) } }) {
            var days = 0, day = min(from, to)
            while day <= max(from, to) {
                if try calendar.isBusinessDay(day) { days += 1 }
                day = try #require(day.adding(days: 1))
            }
            #expect(try businessDays(including: from, to: to) == (to < from ? -days : days), "\(from) \(to)")
        }

        #expect(try calendar.adding(businessDays: 4, to: monday) == friday)
        #expect(try calendar.adding(businessDays: -4, to: friday) == monday)
        #expect(try calendar.businessDays(from: republicDay, to: monday) == 2)
        for year in TurkishCalendar.coveredYears { #expect(try TurkishCalendar.holidays(in: year).filter(\.isHalfDay).count == 3) }
        let friday30 = try #require(TurkishDate(year: 2026, month: 10, day: 30))
        #expect(try !TurkishCalendar(weekend: [.sunday], halfDays: .off, extraDaysOff: [friday30]).isBusinessDay(friday30))
    }

    @Test func validationErrors() {
        #expect(throws: ValidationError.invalidLength) { try TCKN(validating: "1000000014") }
        #expect("\(ValidationError.invalidLength)" == "invalidLength")
    }

    @Test func decoding() throws {
        struct Customer: Codable {
            var id: TCKN
            var iban: TurkishIBAN
        }
        let good = Data(#"{"id":"10000000146","iban":"TR330006100519786457841326"}"#.utf8)
        #expect(try JSONDecoder().decode(Customer.self, from: good).id.rawValue == "10000000146")
        let bad = Data(#"{"id":"10000000147","iban":"TR330006100519786457841326"}"#.utf8)
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(Customer.self, from: bad) }
    }

    @Test func ibans() throws {
        let iban = try #require(TurkishIBAN("tr33 0006 1005 1978 6457 8413 26"))
        #expect(iban.rawValue == "TR330006100519786457841326")
        #expect(iban.formatted == "TR33 0006 1005 1978 6457 8413 26")
        #expect(iban.bankCode == "00061")
        #expect(iban.accountNumber == "0519786457841326")
        #expect("\(iban)" == "TR33 **** 1326")
        #expect(TurkishIBAN("TR340006100519786457841326") == nil)
        #expect(TurkishIBAN("DE89370400440532013000") == nil)
        #expect(TurkishIBAN("330006100519786457841326") == nil)
        #expect(TurkishIBAN("TR33-0006-1005-1978-6457-8413-26") == nil)
    }

    @Test func phoneNumbers() throws {
        for text in ["5321234567", "0532 123 45 67", "+90 (532) 123 45 67", "+90 (0532) 123 45 67", "(+90 532) 123 45 67", "00905321234567"] {
            #expect(PhoneNumber(text)?.e164 == "+905321234567")
        }
        let phone = try #require(PhoneNumber("5321234567"))
        #expect(phone.formatted == "0532 123 45 67")
        #expect(phone.internationalFormatted == "+90 532 123 45 67")
        #expect(phone.kind == .mobile)
        #expect(PhoneNumber("0216 345 67 89")?.kind == .landline)
        #expect(PhoneNumber("0850 123 45 67")?.kind == .nonGeographic)
        #expect(PhoneNumber("0570 123 45 67")?.kind == .nonGeographic)
        let encoded = try JSONEncoder().encode([try #require(PhoneNumber("+905321234567"))])
        #expect(String(decoding: encoded, as: UTF8.self) == #"["5321234567"]"#)
        #expect(PhoneNumber("0213 345 67 89") == nil)
        #expect(PhoneNumber("0823 123 45 67") == nil)
        #expect(PhoneNumber("+1 532 123 4567") == nil)
        #expect(PhoneNumber("444 0 123") == nil)
        #expect(PhoneNumber("112") == nil)
    }

    @Test func licensePlates() throws {
        let plate = try #require(LicensePlate("34abc123"))
        #expect(plate.rawValue == "34ABC123")
        #expect(plate.formatted == "34 ABC 123")
        #expect(plate.provinceCode == 34)
        #expect(plate.province.name == "İstanbul")
        #expect(plate.letters == "ABC")
        #expect(plate.number == "123")
        #expect(LicensePlate("34 ık 123")?.formatted == "34 IK 123")
        #expect(LicensePlate("82 AB 123") == nil)
        #expect(LicensePlate("34 AW 123") == nil)
        #expect(LicensePlate("34 ABC 1234") == nil)
    }

    @Test func turkishText() {
        #expect("ışık istanbul".turkishUppercased() == "IŞIK İSTANBUL")
        #expect("IŞIK İSTANBUL".turkishLowercased() == "ışık istanbul")

        let cities = ["İstanbul", "Iğdır", "Şanlıurfa"]
        let query = "SANLI".turkishSearchKey()
        #expect(cities.filter { $0.turkishSearchKey().contains(query) } == ["Şanlıurfa"])
        #expect("kız".turkishSearchKey() == "kiz")

        #expect(["Zonguldak", "İzmir", "Iğdır", "Çorum"].sorted { $0.turkishPrecedes($1) } == ["Çorum", "Iğdır", "İzmir", "Zonguldak"])
        #expect(["2", "10", "Alican", "Ali Can"].sorted { $0.turkishPrecedes($1) } == ["10", "2", "Ali Can", "Alican"])
        #expect(["Kâr", "karı", "kâr", "Kar", "kar"].sorted { $0.turkishPrecedes($1) } == ["kar", "Kar", "kâr", "Kâr", "karı"])
    }

    /// What people see when a value is printed. The first four hide a part of it, and a plate doesn't.
    @Test func printing() {
        #expect(TCKN("10000000146")?.description == "100********")
        #expect(TurkishIBAN("TR330006100519786457841326")?.description == "TR33 **** 1326")
        #expect(VKN("1234567890")?.description == "123*******")
        #expect(PhoneNumber("5321234567")?.description == "0532 *** ** 67")
        #expect(LicensePlate("34ABC123")?.description == "34 ABC 123")
        #expect(Province(plateCode: 34)?.description == "İstanbul")
        #expect(PostalCode("34000")?.description == "34000")
    }
}
