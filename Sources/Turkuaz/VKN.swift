/// A Turkish tax number (vergi kimlik numarası) that passed its check digit.
///
/// Printing the value shows only `masked`. Use `rawValue` when you need all of it.
public struct VKN: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// All 10 digits, without separators.
    public let rawValue: String

    /// Accepts the same values as `init(rawValue:)`, but says what is wrong with the others.
    public init(validating text: String) throws(ValidationError) {
        guard let digits = digits(in: text.trimmed) else { throw .invalidCharacters }
        guard digits.count == 10 else { throw .invalidLength }
        var sum = 0
        for (index, digit) in digits[..<9].enumerated() {
            let shifted = (digit + 9 - index) % 10
            guard shifted != 0 else { continue }
            let remainder = (shifted << (9 - index)) % 9
            sum += remainder == 0 ? 9 : remainder
        }
        guard digits[9] == (10 - sum % 10) % 10 else { throw .invalidChecksum }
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

    /// The first three digits, for example `123*******`.
    public var masked: String { rawValue.prefix(3) + "*******" }

    /// The same as `masked`, so that the number doesn't end up in logs. Before 0.8.0 this was the whole number.
    public var description: String { masked }
}
