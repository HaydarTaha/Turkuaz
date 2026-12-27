/// A Turkish phone number with its three digit area or operator code.
///
/// Seven digit 444 numbers and short numbers such as 112 aren't covered.
///
/// Printing the value shows only `masked`. Use `formatted`, `e164` or `rawValue` when you need all of it.
public struct PhoneNumber: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// What the first three digits are used for.
    public enum Kind: Sendable {
        /// Starts with 5, apart from the few codes that are `nonGeographic`.
        case mobile
        /// Has an area code, such as 212.
        case landline
        /// Numbers that belong neither to a place nor to a person's mobile line: codes such as 0850 and 0800, paging (0512), and
        /// lines between machines (0570 to 0575).
        case nonGeographic
    }

    /// The 10 digits without a prefix, for example `5321234567`.
    public let rawValue: String
    /// Whether it's a mobile number, a landline or neither.
    public let kind: Kind

    /// Accepts the same values as `init(rawValue:)`, but says what is wrong with the others.
    public init(validating text: String) throws(ValidationError) {
        // The plus can also be inside the parentheses, as in `(+90 312) 345 67 89`.
        let start = text.trimmed.drop { $0 == "(" || $0 == " " || $0 == "\u{A0}" }
        let hasPlus = start.first == "+"

        guard var digits = digits(in: String(hasPlus ? start.dropFirst() : start), ignoring: [" ", "\u{A0}", "-", ".", "(", ")"]) else {
            throw .invalidCharacters
        }
        // Without a plus, 90 is only the country code if there are too many digits for a number that starts with 900.
        if hasPlus {
            guard digits.starts(with: [9, 0]) else { throw .invalidPrefix }
            digits.removeFirst(2)
        } else if (14...15).contains(digits.count), digits.starts(with: [0, 0, 9, 0]) {
            digits.removeFirst(4)
        } else if (12...13).contains(digits.count), digits.starts(with: [9, 0]) {
            digits.removeFirst(2)
        }
        // Many people also write the 0 after the country code, as in `+90 (0312) 345 67 89`.
        if digits.count == 11, digits[0] == 0 { digits.removeFirst() }
        guard digits.count == 10 else { throw .invalidLength }

        let code = digits[0] * 100 + digits[1] * 10 + digits[2]
        switch digits[0] {
        case 2, 3, 4:
            // Inside an area, numbers start with 2 to 9. Mobile numbers have no such rule.
            guard Self.areaCodes.contains(code) else { throw .unknownCode }
            guard digits[3] >= 2 else { throw .invalidFormat }
            kind = .landline
        case 5:
            // New mobile ranges keep opening, so any other 5xx code counts as mobile.
            kind = Self.nonMobileCodes.contains(code) ? .nonGeographic : .mobile
        case 8, 9:
            guard Self.nonGeographicCodes.contains(code) else { throw .unknownCode }
            kind = .nonGeographic
        default:
            throw .unknownCode
        }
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

    /// The way it's dialed inside Türkiye, for example `0532 123 45 67`.
    public var formatted: String { ("0" + rawValue).grouped([4, 3, 2, 2]) }

    /// The way it's written for people abroad, for example `+90 532 123 45 67`.
    public var internationalFormatted: String { "+90 " + rawValue.grouped([3, 3, 2, 2]) }

    /// The form that servers and `tel:` links expect, for example `+905321234567`.
    public var e164: String { "+90" + rawValue }

    /// The area or operator code and the last two digits, for example `0532 *** ** 67`.
    public var masked: String { "0\(rawValue.prefix(3)) *** ** \(rawValue.suffix(2))" }

    /// The same as `masked`, so that the number doesn't end up in logs. Before 0.8.0 this was the whole number.
    public var description: String { masked }

    /// The non-geographic codes BTK lists at https://www.btk.gov.tr/genel-numaralandirma-plani.
    private static let nonGeographicCodes: Set<Int> = [800, 811, 822, 850, 888, 898, 900]

    /// Paging, machine to machine, satellite and railway numbers, from the same list. It leaves out 592, but the numbering regulation gives
    /// that to satellite phones.
    private static let nonMobileCodes: Set<Int> = [512, 570, 571, 572, 573, 574, 575, 592, 594]

    /// The area codes BTK lists at https://www.btk.gov.tr/cografi-numaralar, plus 392 for Northern Cyprus.
    private static let areaCodes: Set<Int> = [
        212, 216, 222, 224, 226, 228, 232, 236, 242, 246, 248, 252, 256, 258, 262, 264, 266, 272, 274, 276, 282, 284, 286, 288,
        312, 318, 322, 324, 326, 328, 332, 338, 342, 344, 346, 348, 352, 354, 356, 358, 362, 364, 366, 368, 370, 372, 374, 376,
        378, 380, 382, 384, 386, 388, 392,
        412, 414, 416, 422, 424, 426, 428, 432, 434, 436, 438, 442, 446, 452, 454, 456, 458, 462, 464, 466, 472, 474, 476, 478,
        482, 484, 486, 488,
    ]
}
