/// A Turkish identity number (T.C. kimlik numarası) that passed its two check digits.
///
/// This is personal data, so printing the value shows only `masked`. Use `rawValue` when you need all of it.
public struct TCKN: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// All 11 digits, without separators.
    public let rawValue: String

    public init?(rawValue: String) {
        guard let digits = digits(in: rawValue), digits.count == 11, digits[0] != 0 else { return nil }
        let odd = digits[0] + digits[2] + digits[4] + digits[6] + digits[8]
        let even = digits[1] + digits[3] + digits[5] + digits[7]
        // `odd * 7 - even` can be negative, so add a multiple of 10 before taking the remainder.
        guard digits[9] == (odd * 7 - even + 40) % 10,
              digits[10] == digits[..<10].reduce(0, +) % 10
        else { return nil }
        self.rawValue = digits.text
    }

    public init?(_ text: String) {
        self.init(rawValue: text)
    }

    /// Whether this looks like a number given to a foreign national. Those start with 99 or 98.
    ///
    /// This only reads the first two digits, so don't treat it as proof of nationality.
    public var isForeignNational: Bool { rawValue.hasPrefix("99") || rawValue.hasPrefix("98") }

    /// The first three digits, for example `100********`.
    ///
    /// The last two are hidden as well, because they are check digits and would narrow down the hidden ones.
    public var masked: String { rawValue.prefix(3) + "********" }

    public var description: String { masked }
}
