import Testing
import Turkuaz

/// Keeps the examples in the README true.
@Test func readmeExamples() {
    #expect(TCKN("10000000146") != nil)
    #expect(TCKN("10000000147") == nil)

    let iban = TurkishIBAN("tr330006100519786457841326")
    #expect(iban?.formatted == "TR33 0006 1005 1978 6457 8413 26")
    #expect(iban?.bankCode == "00061")

    let phone = PhoneNumber("+90 (532) 123 45 67")
    #expect(phone?.formatted == "0532 123 45 67")
    #expect(phone?.e164 == "+905321234567")
    #expect(phone?.kind == .mobile)

    let plate = LicensePlate("34abc123")
    #expect(plate?.formatted == "34 ABC 123")
    #expect(plate?.province.name == "İstanbul")

    // Also in the guide about plates.
    #expect(plate?.province == PostalCode("34000")?.province)

    let province = Province(plateCode: 34)
    #expect(province?.name == "İstanbul")
    #expect(province?.districts.count == 39)
    #expect(Province(name: "istanbul") == province)

    #expect(VKN("1234567890") != nil)
    #expect("ışık istanbul".turkishUppercased() == "IŞIK İSTANBUL")
    #expect("İSTANBUL".turkishSearchKey() == "istanbul")
    #expect("Istanbul".turkishSearchKey() == "istanbul")
}
