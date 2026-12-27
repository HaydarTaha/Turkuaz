/// A Turkish postal code (posta kodu): five digits that start with the plate code of a province.
///
/// Turkuaz has no list of the codes in use, so this checks only how the code is built.
public struct PostalCode: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// All 5 digits as text, because a number would lose the zero at the start of codes such as `01010`.
    public let rawValue: String

    /// The province whose plate code the postal code starts with.
    public let province: Province

    /// Accepts the same values as `init(rawValue:)`, but says what is wrong with the others.
    public init(validating text: String) throws(ValidationError) {
        guard let digits = digits(in: text.trimmed) else { throw .invalidCharacters }
        guard digits.count == 5 else { throw .invalidLength }
        province = try Province(validating: digits[0] * 10 + digits[1])
        rawValue = digits.text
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

    /// The same as `rawValue`.
    public var description: String { rawValue }
}
