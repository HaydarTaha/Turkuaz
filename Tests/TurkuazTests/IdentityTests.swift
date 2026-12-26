import Foundation
import Testing
@testable import Turkuaz

/// Builds the check digits the other way round from the package, so the two can't share a mistake.
private func makeTCKN(from nine: [Int]) -> String {
    let tenth = (0...9).first { candidate in
        let odd = stride(from: 0, through: 8, by: 2).map { nine[$0] }.reduce(0, +)
        let even = stride(from: 1, through: 7, by: 2).map { nine[$0] }.reduce(0, +)
        return (candidate + even) % 10 == (odd * 7) % 10
    }!
    let ten = nine + [tenth]
    return (ten + [ten.reduce(0, +) % 10]).map(String.init).joined()
}

private func randomNine(first: ClosedRange<Int> = 1...9) -> [Int] {
    [Int.random(in: first)] + (0..<8).map { _ in Int.random(in: 0...9) }
}

@Suite struct TCKNTests {
    @Test func acceptsTheWellKnownTestNumber() throws {
        let number = try #require(TCKN("10000000146"))
        #expect(number.rawValue == "10000000146")
        #expect(!number.isForeignNational)
    }

    @Test func acceptsGeneratedNumbersAndRejectsEverySingleTypo() {
        for _ in 0..<200 {
            let text = makeTCKN(from: randomNine())
            #expect(TCKN(text) != nil, "\(text)")
            var characters = Array(text)
            for index in characters.indices {
                let original = characters[index]
                for digit in "0123456789" where digit != original {
                    characters[index] = digit
                    #expect(TCKN(String(characters)) == nil, "\(String(characters))")
                }
                characters[index] = original
            }
        }
    }

    @Test(arguments: ["", "1000000014", "100000001460", "00000000000", "11111111111", "1000000014a", "١٠٠٠٠٠٠٠١٤٦", "10000000147"])
    func rejects(text: String) {
        #expect(TCKN(text) == nil)
    }

    @Test func ignoresSpaces() {
        #expect(TCKN(" 100 000 001 46 ")?.rawValue == "10000000146")
    }

    @Test func recognizesForeignNationals() {
        #expect(TCKN(makeTCKN(from: [9, 9, 1, 2, 3, 4, 5, 6, 7]))?.isForeignNational == true)
        #expect(TCKN(makeTCKN(from: [9, 8, 1, 2, 3, 4, 5, 6, 7]))?.isForeignNational == true)
        #expect(TCKN(makeTCKN(from: [9, 7, 1, 2, 3, 4, 5, 6, 7]))?.isForeignNational == false)
    }

    @Test func handlesANegativeCheckSum() {
        // Here the odd digits times 7 minus the even digits is -29.
        #expect(TCKN("19090909018") != nil)
    }

    @Test func printingHidesTheNumber() throws {
        let number = try #require(TCKN("10000000146"))
        #expect("\(number)" == "100********")
        #expect(!String(reflecting: number).contains("10000000146"))
    }
}

@Suite struct VKNTests {
    @Test(arguments: ["3973535717", "2037637860", "2823097943", "2012460224", "1234567890", "0000000001"])
    func accepts(text: String) {
        #expect(VKN(text)?.rawValue == text)
    }

    @Test(arguments: ["", "123456789", "12345678901", "1234567891", "3973535718", "123456789O", "0000000000", "2222222222"])
    func rejects(text: String) {
        #expect(VKN(text) == nil)
    }

    @Test func exactlyOneLastDigitIsValid() {
        for _ in 0..<500 {
            let nine = randomNine(first: 0...9).map(String.init).joined()
            #expect((0...9).filter { VKN(nine + String($0)) != nil }.count == 1, "\(nine)")
        }
    }
}

@Suite struct CodableTests {
    struct Customer: Codable, Equatable {
        var id: TCKN
        var iban: TurkishIBAN
    }

    @Test func storesPlainStrings() throws {
        let customer = Customer(id: try #require(TCKN("10000000146")), iban: try #require(TurkishIBAN("TR330006100519786457841326")))
        let data = try JSONEncoder().encode(customer)
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: String])
        #expect(json == ["id": "10000000146", "iban": "TR330006100519786457841326"])
        #expect(try JSONDecoder().decode(Customer.self, from: data) == customer)
    }

    @Test func refusesInvalidValues() {
        let json = Data(#"{"id":"10000000147","iban":"TR330006100519786457841326"}"#.utf8)
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(Customer.self, from: json) }
    }
}
