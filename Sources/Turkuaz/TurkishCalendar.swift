/// Public holidays and business days in Turkey.
///
/// It only knows the years in `coveredYears`. For any other year it throws `UnknownYear`, and never says that a day isn't a holiday.
///
/// Extra days that the government gives its employees between holidays aren't in the law, so they aren't here either. Add the ones that matter
/// to you as `extraDaysOff`.
public struct TurkishCalendar: Hashable, Sendable {
    /// How a day counts when the holiday starts at 13:00.
    public enum HalfDays: Hashable, Sendable {
        /// It's a business day, because people work in the morning.
        case worked
        /// It's a day off.
        case off
    }

    /// There is no holiday data for this year.
    public struct UnknownYear: Error, Hashable, Sendable {
        /// The year without data.
        public let year: Int

        /// Useful for comparing in your own tests.
        public init(year: Int) {
            self.year = year
        }
    }

    /// The days of the week without work.
    public var weekend: Set<TurkishDate.Weekday>
    /// How a day counts when the holiday starts at 13:00.
    public var halfDays: HalfDays
    /// Your own days off, such as administrative leave or a company holiday.
    public var extraDaysOff: Set<TurkishDate>

    /// Without arguments, Saturday and Sunday are free and half days are business days.
    public init(weekend: Set<TurkishDate.Weekday> = [.saturday, .sunday], halfDays: HalfDays = .worked, extraDaysOff: Set<TurkishDate> = []) {
        self.weekend = weekend
        self.halfDays = halfDays
        self.extraDaysOff = extraDaysOff
    }
}

// MARK: - Holidays

extension TurkishCalendar {
    /// The years with verified dates: 2025, 2026 and 2027.
    public static var coveredYears: ClosedRange<Int> { PublicHoliday.coveredYears }

    /// Every public holiday of the year, from the first day to the last. Half days are in the list too.
    public static func holidays(in year: Int) throws(UnknownYear) -> [PublicHoliday] {
        try check(year)
        return PublicHoliday.all.filter { $0.date.year == year }
    }

    /// The public holidays on this day. There are two when a religious holiday falls on a national one, as on 19 May 2027.
    public static func holidays(on date: TurkishDate) throws(UnknownYear) -> [PublicHoliday] {
        try check(date.year)
        return PublicHoliday.byDate[date] ?? []
    }

    private static func check(_ year: Int) throws(UnknownYear) {
        guard coveredYears.contains(year) else { throw UnknownYear(year: year) }
    }
}

// MARK: - Business days

extension TurkishCalendar {
    /// Whether people work on this day: it isn't in the weekend, a public holiday or one of your extra days off.
    ///
    /// A day whose afternoon is a holiday is a business day too, unless `halfDays` is `.off`.
    public func isBusinessDay(_ date: TurkishDate) throws(UnknownYear) -> Bool {
        let holidays = try Self.holidays(on: date)
        guard !weekend.contains(date.weekday), !extraDaysOff.contains(date) else { return false }
        return holidays.allSatisfy { $0.isHalfDay && halfDays == .worked }
    }

    /// The number of business days after `start`, up to `end`. The start isn't counted, and the end is.
    ///
    /// From a Monday to the Friday after it is 4. If the end is earlier, the number is negative, and again only the end is counted.
    public func businessDays(from start: TurkishDate, to end: TurkishDate) throws(UnknownYear) -> Int {
        // Both have to be known, and then every day between them is too.
        _ = try Self.holidays(on: start)
        _ = try Self.holidays(on: end)
        let step = start <= end ? 1 : -1
        var count = 0
        var date = start
        while date != end, let next = date.adding(days: step) {
            date = next
            if try isBusinessDay(date) { count += step }
        }
        return count
    }

    /// The day this many business days after `start`, or before it for a negative number. The start isn't counted.
    ///
    /// Zero gives the start itself, also when it's a day off. It throws when the count goes past the covered years, so it never runs for long.
    public func adding(businessDays: Int, to start: TurkishDate) throws(UnknownYear) -> TurkishDate {
        _ = try Self.holidays(on: start)
        let step = businessDays < 0 ? -1 : 1
        var remaining = businessDays.magnitude
        var date = start
        while remaining > 0, let next = date.adding(days: step) {
            date = next
            if try isBusinessDay(date) { remaining -= 1 }
        }
        return date
    }
}
