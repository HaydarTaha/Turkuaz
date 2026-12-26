/// A Turkish tax number (vergi kimlik numarası) that passed its check digit.
public struct VKN: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// All 10 digits, without separators.
    public let rawValue: String

    public init?(rawValue: String) {
        guard let digits = digits(in: rawValue), digits.count == 10 else { return nil }
        var sum = 0
        for (index, digit) in digits[..<9].enumerated() {
            let shifted = (digit + 9 - index) % 10
            guard shifted != 0 else { continue }
            let remainder = (shifted << (9 - index)) % 9
            sum += remainder == 0 ? 9 : remainder
        }
        guard digits[9] == (10 - sum % 10) % 10 else { return nil }
        self.rawValue = digits.text
    }

    public init?(_ text: String) {
        self.init(rawValue: text)
    }

    public var description: String { rawValue }
}
