/// A Turkish identity number (T.C. kimlik numarası) that passed its two check digits.
///
/// This is personal data, so printing the value shows only `masked`. Use `rawValue` when you need all of it.
public struct TCKN: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// All 11 digits, without separators.
    public let rawValue: String

    /// Accepts the same values as `init(rawValue:)`, but says what is wrong with the others.
    public init(validating text: String) throws(ValidationError) {
        guard let digits = digits(in: text.trimmed) else { throw .invalidCharacters }
        guard digits.count == 11 else { throw .invalidLength }
        guard digits[0] != 0 else { throw .invalidPrefix }
        let odd = digits[0] + digits[2] + digits[4] + digits[6] + digits[8]
        let even = digits[1] + digits[3] + digits[5] + digits[7]
        // `odd * 7 - even` can be negative, so add a multiple of 10 before taking the remainder.
        guard digits[9] == (odd * 7 - even + 40) % 10,
              digits[10] == digits[..<10].reduce(0, +) % 10
        else { throw .invalidChecksum }
        self.rawValue = digits.text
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

    /// Whether this looks like a number given to a foreign national. Those start with 99 or 98.
    ///
    /// This only reads the first two digits, so don't treat it as proof of nationality.
    public var isForeignNational: Bool { rawValue.hasPrefix("99") || rawValue.hasPrefix("98") }

    /// The first three digits, for example `100********`.
    ///
    /// The last two are hidden as well, because they are check digits and would narrow down the hidden ones.
    public var masked: String { rawValue.prefix(3) + "********" }

    /// The same as `masked`, so that the number doesn't end up in logs.
    public var description: String { masked }
}
