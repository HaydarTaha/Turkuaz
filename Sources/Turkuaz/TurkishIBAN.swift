/// A Turkish IBAN that has the central bank's layout and passed the ISO 13616 check.
///
/// Printing the value shows only `masked`. Use `rawValue` or `formatted` when you need all of it.
public struct TurkishIBAN: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// All 26 characters, starting with `TR` and without spaces.
    public let rawValue: String

    /// Accepts the same values as `init(rawValue:)`, but says what is wrong with the others.
    public init(validating text: String) throws(ValidationError) {
        let characters = text.trimmed
            .filter { $0 != " " && $0 != "\u{A0}" }
            .map { $0.isASCII ? Character($0.uppercased()) : $0 }
        // Digits stand for themselves and letters count up from A = 10, as ISO 13616 asks.
        let values = characters.compactMap { $0.ibanValue }
        guard values.count == characters.count else { throw .invalidCharacters }
        guard characters.count < 2 || characters.starts(with: "TR") else { throw .invalidPrefix }
        guard characters.count == 26 else { throw .invalidLength }
        // The central bank allows letters, but only in the country code and the 16 character account number.
        guard values[2..<10].allSatisfy({ $0 < 10 }) else { throw .invalidCharacters }
        // The digit after the bank code is reserved, and the central bank sets it to zero in every IBAN.
        guard values[9] == 0 else { throw .invalidFormat }
        // The check digits are 98 minus a remainder of 0 to 96, so they are never 00, 01 or 99.
        // Those three would pass the check below, because they leave the same remainder as 97, 98 and 02.
        guard (2...98).contains(values[2] * 10 + values[3]) else { throw .invalidChecksum }
        // The country code and check digits move to the end before the remainder is taken.
        let remainder = (values[4...] + values[..<4]).reduce(0) { ($0 * ($1 < 10 ? 10 : 100) + $1) % 97 }
        guard remainder == 1 else { throw .invalidChecksum }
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

    /// The five digits that identify the bank, for example `00061`.
    public var bankCode: String { String(rawValue.dropFirst(4).prefix(5)) }

    /// The last 16 characters. The central bank allows letters here as well as digits.
    public var accountNumber: String { String(rawValue.suffix(16)) }

    /// Groups of four, for example `TR33 0006 1005 1978 6457 8413 26`.
    public var formatted: String { rawValue.grouped([4, 4, 4, 4, 4, 4, 2]) }

    /// The first and last four characters, for example `TR33 **** 1326`.
    public var masked: String { rawValue.prefix(4) + " **** " + rawValue.suffix(4) }

    /// The same as `masked`, so that the IBAN doesn't end up in logs.
    public var description: String { masked }
}

extension Character {
    /// 0 to 9 for digits and 10 to 35 for the capital letters A to Z.
    fileprivate var ibanValue: Int? {
        switch self {
        case "0"..."9": wholeNumberValue
        case "A"..."Z": asciiValue.map { Int($0) - 55 }
        default: nil
        }
    }
}
