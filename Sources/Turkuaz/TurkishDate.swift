import Foundation

/// A day on the calendar, without a time or a time zone.
///
/// Holidays belong to days, not to moments. A `Date` is a moment, so the same one can be 28 October on one device and 29 October on another.
/// This type always stays the same day. It uses the Gregorian calendar for the years 1 to 9999, also for
/// the time before 1582, when Foundation switches to the older Julian calendar.
///
/// It's stored as text such as `2026-10-29`.
public struct TurkishDate: RawRepresentable, Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    /// 1 to 9999
    public let year: Int
    /// 1 to 12
    public let month: Int
    /// 1 to 31
    public let day: Int

    /// Returns `nil` if there is no such day, for example 29 February 2027.
    public init?(year: Int, month: Int, day: Int) {
        guard (1...9999).contains(year), (1...12).contains(month), (1...Self.lastDay(of: month, in: year)).contains(day) else { return nil }
        self.init(uncheckedYear: year, month: month, day: day)
    }

    /// Reads a day such as `2026-10-29`. No other way of writing it is accepted.
    public init(validating text: String) throws(ValidationError) {
        let characters = Array(text)
        guard characters.allSatisfy({ $0 == "-" || ($0.isASCII && $0.isWholeNumber) }) else { throw .invalidCharacters }
        guard characters.count == 10 else { throw .invalidLength }
        let parts = text.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.map(\.count) == [4, 2, 2], let year = Int(parts[0]), let month = Int(parts[1]), let day = Int(parts[2]),
              let value = Self(year: year, month: month, day: day)
        else { throw .invalidFormat }
        self = value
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

    /// The day it is in Turkey at this moment, whatever the device's time zone is. Returns `nil` outside the years 1 to 9999.
    public init?(_ date: Date) {
        let local = date.timeIntervalSince1970 + Double(Self.timeZone.secondsFromGMT(for: date))
        let days = (local / 86_400).rounded(.down)
        guard abs(days) < 10_000_000 else { return nil }
        self.init(dayNumber: Int(days))
    }

    /// Decodes a string. The error for an invalid one doesn't contain it.
    public init(from decoder: any Decoder) throws {
        self = try decodeValidated(from: decoder) { try Self(validating: $0) }
    }

    init(uncheckedYear year: Int, month: Int, day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// Turkey's time zone, Europe/Istanbul. Use it when you show `startOfDay` with a date formatter.
    ///
    /// If a Linux system has no time zone data, this is three hours ahead of UTC, which is right since September 2016.
    public static let timeZone = TimeZone(identifier: "Europe/Istanbul") ?? TimeZone(secondsFromGMT: 3 * 3600)!

    /// For example `2026-10-29`.
    public var rawValue: String {
        [(year, 4), (month, 2), (day, 2)].map { number, width in
            let digits = String(number)
            return String(repeating: "0", count: width - digits.count) + digits
        }.joined(separator: "-")
    }

    /// The same as `rawValue`.
    public var description: String { rawValue }

    /// The moment when this day begins in Turkey.
    public var startOfDay: Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = Self.timeZone
        // Turkey has always been two to four hours ahead of UTC, so 09:00 UTC is around noon there.
        return calendar.startOfDay(for: Date(timeIntervalSince1970: Double(dayNumber) * 86_400 + 9 * 3600))
    }

    /// Whether the left day is earlier.
    public static func < (left: TurkishDate, right: TurkishDate) -> Bool {
        (left.year, left.month, left.day) < (right.year, right.month, right.day)
    }
}

// MARK: - Counting days

extension TurkishDate {
    /// A day of the week. The numbers start with Monday as 1, unlike in Foundation's `Calendar`, where Sunday is 1.
    public enum Weekday: Int, CaseIterable, Codable, Sendable {
        /// Pazartesi
        case monday = 1
        /// Salı
        case tuesday
        /// Çarşamba
        case wednesday
        /// Perşembe
        case thursday
        /// Cuma
        case friday
        /// Cumartesi
        case saturday
        /// Pazar
        case sunday
    }

    /// The day of the week.
    public var weekday: Weekday {
        // 1 January 1970 was a Thursday.
        let index = (dayNumber + 3) % 7
        return Weekday.allCases[index < 0 ? index + 7 : index]
    }

    /// The day this many days later, or earlier for a negative number. Returns `nil` outside the years 1 to 9999.
    public func adding(days: Int) -> TurkishDate? {
        let (number, overflow) = dayNumber.addingReportingOverflow(days)
        return overflow ? nil : Self(dayNumber: number)
    }

    /// How many days later the other day is. It's negative if the other day is earlier.
    public func days(to other: TurkishDate) -> Int {
        other.dayNumber - dayNumber
    }

    private static func lastDay(of month: Int, in year: Int) -> Int {
        let isLeap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
        return month == 2 ? (isLeap ? 29 : 28) : [4, 6, 9, 11].contains(month) ? 30 : 31
    }

    // Both ways follow Howard Hinnant's "chrono-Compatible Low-Level Date Algorithms". Years start in March there, so that a leap day comes last.

    /// Days since 1 January 1970.
    private var dayNumber: Int {
        let shifted = month > 2 ? year : year - 1
        let dayOfYear = (153 * (month > 2 ? month - 3 : month + 9) + 2) / 5 + day - 1
        return shifted * 365 + shifted / 4 - shifted / 100 + shifted / 400 + dayOfYear - 719_468
    }

    private init?(dayNumber: Int) {
        let first = Self(uncheckedYear: 1, month: 1, day: 1).dayNumber, last = Self(uncheckedYear: 9999, month: 12, day: 31).dayNumber
        guard (first...last).contains(dayNumber) else { return nil }
        let days = dayNumber + 719_468
        // 146,097 days make 400 years.
        let era = days / 146_097, dayOfEra = days % 146_097
        let yearOfEra = (dayOfEra - dayOfEra / 1460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
        let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
        let shiftedMonth = (5 * dayOfYear + 2) / 153
        let month = shiftedMonth < 10 ? shiftedMonth + 3 : shiftedMonth - 9
        self.init(
            uncheckedYear: era * 400 + yearOfEra + (month <= 2 ? 1 : 0), month: month, day: dayOfYear - (153 * shiftedMonth + 2) / 5 + 1)
    }
}
