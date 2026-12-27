/// A Turkish licence plate: a province code, one to three letters, then digits.
///
/// Covers the six layouts in article 34 of the vehicle registration regulation. Police and diplomatic plates share them,
/// so they are accepted too. Military, protocol, name and work machine plates aren't covered.
public struct LicensePlate: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// The plate without spaces, for example `34ABC123`.
    public let rawValue: String
    /// The province the vehicle was registered in. Its name is `province.name`, for example `İstanbul`.
    ///
    /// Before 0.7.0 this was the name itself.
    public let province: Province
    /// The one to three letters in the middle, for example `ABC`.
    public let letters: String
    /// The digits at the end as text, because they can start with a zero.
    public let number: String

    /// Accepts the same values as `init(rawValue:)`, but says what is wrong with the others.
    public init(validating text: String) throws(ValidationError) {
        let compact = text.trimmed.filter { $0 != " " && $0 != "\u{A0}" && $0 != "-" }
        guard !compact.isEmpty else { throw .invalidLength }
        // Plates have a plain I and never İ. Turkish keyboards make it easy to type either, so both are read as I.
        let characters = compact.map { $0 == "ı" || $0 == "İ" ? "I" : Character($0.isASCII ? $0.uppercased() : String($0)) }

        // The ASCII check comes first because "B" with an accent also sorts between A and Z.
        guard characters.allSatisfy({ $0.isASCII && ($0.isWholeNumber || ("A"..."Z").contains($0)) && !["Q", "W", "X"].contains($0) }) else {
            throw .invalidCharacters
        }

        let province = characters.prefix(2)
        let letters = characters.dropFirst(2).prefix { !$0.isWholeNumber }
        let number = characters.dropFirst(2 + letters.count)

        guard province.count == 2, let code = Int(String(province)) else { throw .invalidFormat }
        self.province = try Province(validating: code)
        guard number.allSatisfy({ $0.isWholeNumber }), number.contains(where: { $0 != "0" }),
              Self.digitCounts[letters.count]?.contains(number.count) == true
        else { throw .invalidFormat }

        self.letters = String(letters)
        self.number = String(number)
        self.rawValue = String(characters)
    }

    /// Reads the same text as `init(validating:)`, and returns `nil` for the rest.
    public init?(rawValue: String) {
        guard let value = try? Self(validating: rawValue) else { return nil }
        self = value
    }

    /// The same as `init(rawValue:)`, but shorter.
    public init?(_ text: String) {
        self.init(rawValue: text)
    }

    /// Decodes a string. The error for an invalid one doesn't contain it.
    public init(from decoder: any Decoder) throws {
        self = try decodeValidated(from: decoder) { try Self(validating: $0) }
    }

    /// The province code, from 1 to 81. It's the same as `province.plateCode`.
    public var provinceCode: Int { province.plateCode }

    /// The plate as it's printed, for example `34 ABC 123`.
    public var formatted: String { "\(rawValue.prefix(2)) \(letters) \(number)" }

    /// The same as `formatted`, so printing shows the whole plate.
    public var description: String { formatted }

    /// How many digits can follow one, two or three letters.
    private static let digitCounts: [Int: ClosedRange<Int>] = [1: 4...5, 2: 3...4, 3: 2...3]

    /// Province names in plate order, starting with 01.
    @available(*, deprecated, message: "Use Province.all.map(\\.name)")
    public static let provinces = Province.names
}
