import Foundation
import Testing
import Turkuaz

private func day(_ text: String) -> TurkishDate {
    guard let date = TurkishDate(text) else { fatalError("\(text) isn't a day") }
    return date
}

private func moment(_ text: String) throws -> Date {
    try #require(ISO8601DateFormatter().date(from: text))
}

@Suite struct TurkishDateTests {
    @Test func readsAndWrites() throws {
        let date = try #require(TurkishDate(year: 2026, month: 10, day: 29))
        #expect(date.rawValue == "2026-10-29" && "\(date)" == "2026-10-29")
        #expect(day("2026-10-29") == date)
        #expect(TurkishDate(year: 7, month: 1, day: 2)?.rawValue == "0007-01-02")
        #expect(String(decoding: try JSONEncoder().encode([date]), as: UTF8.self) == #"["2026-10-29"]"#)
        #expect(try JSONDecoder().decode([TurkishDate].self, from: Data(#"["2026-10-29"]"#.utf8)) == [date])
        #expect(throws: DecodingError.self) { try JSONDecoder().decode([TurkishDate].self, from: Data(#"["2026-02-29"]"#.utf8)) }
    }

    @Test(arguments: [
        ("2026-02-29", .invalidFormat), ("2026-13-01", .invalidFormat), ("2026-00-10", .invalidFormat), ("2026-04-31", .invalidFormat),
        ("0000-01-01", .invalidFormat), ("29-10-2026", .invalidFormat), ("2026-1-029", .invalidFormat), ("----------", .invalidFormat),
        ("2026-1-1", .invalidLength), ("", .invalidLength), ("20261029", .invalidLength), ("12026-10-29", .invalidLength),
        ("29.10.2026", .invalidCharacters), ("2026/10/29", .invalidCharacters), ("٢٠٢٦-10-29", .invalidCharacters), ("2026-10-29 ", .invalidCharacters),
    ] as [(String, ValidationError)])
    func refuses(text: String, error: ValidationError) {
        #expect(throws: error) { try TurkishDate(validating: text) }
        #expect(TurkishDate(text) == nil && TurkishDate(rawValue: text) == nil)
    }

    @Test func knowsLeapYears() {
        #expect(TurkishDate(year: 2028, month: 2, day: 29) != nil)
        #expect(TurkishDate(year: 2000, month: 2, day: 29) != nil)
        #expect(TurkishDate(year: 2100, month: 2, day: 29) == nil)
        #expect(TurkishDate(year: 2027, month: 2, day: 29) == nil)
        #expect(day("2028-02-28").adding(days: 1) == day("2028-02-29"))
        #expect(day("2027-02-28").adding(days: 1) == day("2027-03-01"))
        #expect(TurkishDate(year: .max, month: 1, day: 1) == nil && TurkishDate(year: 2026, month: .min, day: .max) == nil)
    }

    /// The calendar repeats every 400 years, so this walks through all of its days once. Then it compares with Foundation from 1900 to 2100.
    @Test func countsEveryDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "UTC"))
        let first = day("1900-01-01"), last = day("2300-01-01")
        var date = first, count = 0, wrong = 0
        while date < last, let next = date.adding(days: 1) {
            count += 1
            let isNext = next.day == date.day + 1 && next.month == date.month && next.year == date.year
                || next.day == 1 && (next.month == date.month + 1 && next.year == date.year || next.month == 1 && date.month == 12 && next.year == date.year + 1)
            if !isNext || next.weekday.rawValue != date.weekday.rawValue % 7 + 1 || TurkishDate(year: next.year, month: next.month, day: next.day) != next { wrong += 1 }
            date = next
        }
        #expect(date == last && count == 146_097 && first.days(to: last) == count && wrong == 0)
        #expect(day("0001-01-01").days(to: day("9999-12-31")) == 3_652_058)
        for offset in stride(from: 0, through: 3_652_058, by: 997) {
            let date = try #require(day("0001-01-01").adding(days: offset))
            #expect(day("0001-01-01").days(to: date) == offset && TurkishDate(date.rawValue) == date)
        }
        for offset in stride(from: -25_567, to: 47_482, by: 13) {
            let parts = calendar.dateComponents([.year, .month, .day, .weekday], from: Date(timeIntervalSince1970: Double(offset) * 86_400))
            let date = try #require(day("1970-01-01").adding(days: offset))
            #expect(date.year == parts.year && date.month == parts.month && date.day == parts.day && date.weekday.rawValue % 7 + 1 == parts.weekday)
        }
    }

    @Test func staysInRange() {
        #expect(day("9999-12-31").adding(days: 1) == nil)
        #expect(day("0001-01-01").adding(days: -1) == nil)
        #expect(day("2026-10-29").adding(days: .max) == nil)
        #expect(day("2026-10-29").adding(days: .min) == nil)
        #expect(day("1969-01-01").adding(days: .min) == nil)
        #expect(day("2026-10-29").adding(days: 0) == day("2026-10-29"))
        #expect(day("2026-12-31").days(to: day("2027-01-01")) == 1)
        #expect(day("2027-01-01").days(to: day("2026-12-31")) == -1)
        #expect(day("2026-12-31") < day("2027-01-01"))
    }
}

/// Changing the time zone of the whole process is only safe one test at a time.
@Suite(.serialized) struct TimeZoneTests {
    @Test(arguments: ["Pacific/Honolulu", "America/New_York", "UTC", "Europe/Istanbul", "Asia/Tokyo", "Pacific/Kiritimati"])
    func deviceDoesNotMatter(zone: String) throws {
        let before = NSTimeZone.default
        defer { NSTimeZone.default = before }
        NSTimeZone.default = try #require(TimeZone(identifier: zone))
        // Midnight in Turkey is 21:00 UTC on the day before.
        #expect(TurkishDate(try moment("2026-10-28T20:59:59Z")) == day("2026-10-28"))
        #expect(TurkishDate(try moment("2026-10-28T21:00:00Z")) == day("2026-10-29"))
        #expect(TurkishDate(try moment("2026-10-29T20:59:59Z")) == day("2026-10-29"))
        #expect(TurkishDate(try moment("2026-12-31T21:00:00Z")) == day("2027-01-01"))
        #expect(day("2026-10-29").startOfDay == (try moment("2026-10-28T21:00:00Z")))
        // In winter, until 2016, Turkey was two hours ahead.
        #expect(TurkishDate(try moment("2015-01-15T21:59:59Z")) == day("2015-01-15"))
        #expect(TurkishDate(try moment("2015-01-15T22:00:00Z")) == day("2015-01-16"))
    }

    @Test func startsEveryDayOnce() throws {
        var date = day("1970-01-01")
        while date < day("2040-01-01") {
            let start = date.startOfDay
            #expect(TurkishDate(start) == date && TurkishDate(start.addingTimeInterval(-1)) == date.adding(days: -1))
            date = try #require(date.adding(days: 1))
        }
    }

    @Test func survivesStrangeMoments() {
        // Foundation counts this one on the older Julian calendar. On the Gregorian calendar it's two days before the year 1.
        #expect(TurkishDate(Date.distantPast) == nil)
        #expect(TurkishDate(Date.distantFuture)?.year == 4001)
        for seconds in [1e15, -1e15, 1e300, -1e300, .infinity, -.infinity, .nan] {
            #expect(TurkishDate(Date(timeIntervalSince1970: seconds)) == nil)
        }
    }
}

@Suite struct HolidayTests {
    /// Written out by hand from law 2429 and the ministry's circulars. `h` is a half day.
    static let expected: [Int: String] = [
        2025: "01-01 03-29h 03-30 03-31 04-01 04-23 05-01 05-19 06-05h 06-06 06-07 06-08 06-09 07-15 08-30 10-28h 10-29",
        2026: "01-01 03-19h 03-20 03-21 03-22 04-23 05-01 05-19 05-26h 05-27 05-28 05-29 05-30 07-15 08-30 10-28h 10-29",
        2027: "01-01 03-08h 03-09 03-10 03-11 04-23 05-01 05-15h 05-16 05-17 05-18 05-19 05-19 07-15 08-30 10-28h 10-29",
    ]

    @Test func matchesTheLaw() throws {
        #expect(Self.expected.keys.sorted() == Array(TurkishCalendar.coveredYears))
        for year in TurkishCalendar.coveredYears {
            let holidays = try TurkishCalendar.holidays(in: year)
            #expect(holidays.map { $0.date.rawValue.dropFirst(5) + ($0.isHalfDay ? "h" : "") }.joined(separator: " ") == Self.expected[year])
            for holiday in holidays { #expect(try TurkishCalendar.holidays(on: holiday.date).contains(holiday)) }
            for (kind, days) in [(PublicHoliday.Kind.ramazanBayrami, 3), (.kurbanBayrami, 4), (.republicDay, 1)] {
                #expect(holidays.filter { $0.kind == kind && !$0.isHalfDay }.count == days)
                #expect(holidays.filter { $0.kind == kind && $0.isHalfDay }.count == 1)
            }
        }
    }

    @Test func hasNames() throws {
        #expect(try TurkishCalendar.holidays(on: day("2026-10-29")).map(\.name) == ["Cumhuriyet Bayramı"])
        #expect(try TurkishCalendar.holidays(on: day("2026-03-19")).map(\.name) == ["Ramazan Bayramı arifesi"])
        #expect(try TurkishCalendar.holidays(on: day("2026-03-18")).isEmpty)
        #expect(try TurkishCalendar.holidays(on: day("2027-05-19")).map(\.kind) == [.kurbanBayrami, .youthAndSports])
    }

    /// The ministry's circulars also say how much of each holiday falls on working days.
    @Test(arguments: [("2025-03-28", "2025-04-01", 2), ("2025-06-04", "2025-06-09", 2.5), ("2026-03-18", "2026-03-22", 1.5), ("2026-05-25", "2026-05-30", 3.5), ("2027-03-07", "2027-03-11", 3.5)])
    func matchesTheCirculars(before: String, last: String, lost: Double) throws {
        let start = day(before), end = day(last)
        var weekdays = 0
        for offset in 1...start.days(to: end) where (start.adding(days: offset)?.weekday.rawValue ?? 7) < 6 { weekdays += 1 }
        let worked = try TurkishCalendar(halfDays: .worked).businessDays(from: start, to: end)
        let off = try TurkishCalendar(halfDays: .off).businessDays(from: start, to: end)
        #expect(Double(weekdays) - Double(worked + off) / 2 == lost)
    }

    @Test(arguments: [2024, 2028, 2016, 1, 9999])
    func neverGuessesAYear(year: Int) throws {
        let unknown = TurkishCalendar.UnknownYear(year: year), calendar = TurkishCalendar()
        // 29 October, a Saturday or a Sunday could be answered without data, but one rule for the whole year is clearer.
        for offset in 0..<365 {
            let date = try #require(TurkishDate(year: year, month: 1, day: 1)?.adding(days: offset))
            #expect(throws: unknown) { try TurkishCalendar.holidays(on: date) }
            #expect(throws: unknown) { try calendar.isBusinessDay(date) }
        }
        let date = try #require(TurkishDate(year: year, month: 10, day: 29))
        #expect(throws: unknown) { try TurkishCalendar.holidays(in: year) }
        #expect(throws: unknown) { try calendar.businessDays(from: date, to: date) }
        #expect(throws: unknown) { try calendar.businessDays(from: day("2026-01-05"), to: date) }
        #expect(throws: unknown) { try calendar.businessDays(from: date, to: day("2026-01-05")) }
        #expect(throws: unknown) { try calendar.adding(businessDays: 0, to: date) }
        #expect(throws: unknown) { try calendar.adding(businessDays: 1, to: date) }
        #expect(throws: TurkishCalendar.UnknownYear(year: .max)) { try TurkishCalendar.holidays(in: .max) }
    }
}

@Suite struct BusinessDayTests {
    let calendar = TurkishCalendar()

    @Test func followsYourRules() throws {
        #expect(try calendar.isBusinessDay(day("2026-10-27")))
        #expect(try !calendar.isBusinessDay(day("2026-10-29")))
        #expect(try !calendar.isBusinessDay(day("2026-10-31")))
        // The afternoon of 28 October is a holiday.
        #expect(try calendar.isBusinessDay(day("2026-10-28")))
        #expect(try !TurkishCalendar(halfDays: .off).isBusinessDay(day("2026-10-28")))
        #expect(try TurkishCalendar(weekend: [.sunday]).isBusinessDay(day("2026-10-31")))
        #expect(try !TurkishCalendar(extraDaysOff: [day("2026-10-30")]).isBusinessDay(day("2026-10-30")))
        // A half day and an extra day off at once.
        #expect(try !TurkishCalendar(extraDaysOff: [day("2026-10-28")]).isBusinessDay(day("2026-10-28")))
        // 19 May 2027 has two holidays.
        #expect(try !calendar.isBusinessDay(day("2027-05-19")))
    }

    @Test(arguments: [
        ("2026-11-02", "2026-11-06", 4), ("2026-11-06", "2026-11-02", -4), ("2026-11-02", "2026-11-02", 0), ("2026-10-29", "2026-10-29", 0),
        ("2026-10-28", "2026-11-02", 2), ("2026-10-30", "2026-11-01", 0),
        // Across the new year: Friday 1 January 2027 is a holiday.
        ("2026-12-31", "2027-01-04", 1), ("2027-01-04", "2026-12-31", -1),
    ])
    func counts(start: String, end: String, count: Int) throws {
        #expect(try calendar.businessDays(from: day(start), to: day(end)) == count)
    }

    @Test(arguments: [
        ("2026-10-28", 1, "2026-10-30"), ("2026-10-30", -1, "2026-10-28"), ("2026-10-29", 1, "2026-10-30"), ("2026-10-29", -1, "2026-10-28"),
        ("2026-10-29", 0, "2026-10-29"), ("2026-10-31", 0, "2026-10-31"), ("2026-12-31", 1, "2027-01-04"), ("2027-01-04", -1, "2026-12-31"),
        // Friday to Tuesday, over the holiday from 19 to 22 March.
        ("2026-03-19", 1, "2026-03-23"), ("2026-05-26", 1, "2026-06-01"),
    ])
    func adds(start: String, count: Int, end: String) throws {
        #expect(try calendar.adding(businessDays: count, to: day(start)) == day(end))
    }

    @Test func countingUndoesAdding() throws {
        for calendar in [calendar, TurkishCalendar(weekend: [.sunday], halfDays: .off), TurkishCalendar(weekend: [], extraDaysOff: [day("2026-07-01")])] {
            var start = day("2026-01-01")
            while start.year == 2026 {
                for count in [-200, -21, -1, 0, 1, 5, 200] {
                    let end = try calendar.adding(businessDays: count, to: start)
                    #expect(try calendar.businessDays(from: start, to: end) == count)
                }
                start = try #require(start.adding(days: 11))
            }
        }
    }

    @Test func stopsAtTheEdge() throws {
        #expect(throws: TurkishCalendar.UnknownYear(year: 2028)) { try calendar.adding(businessDays: 1, to: day("2027-12-31")) }
        #expect(throws: TurkishCalendar.UnknownYear(year: 2024)) { try calendar.adding(businessDays: -1, to: day("2025-01-02")) }
        #expect(throws: TurkishCalendar.UnknownYear(year: 2028)) { try calendar.adding(businessDays: .max, to: day("2025-01-01")) }
        #expect(throws: TurkishCalendar.UnknownYear(year: 2024)) { try calendar.adding(businessDays: .min, to: day("2027-12-31")) }
        #expect(try calendar.businessDays(from: day("2025-01-01"), to: day("2027-12-31")) > 700)
        // A week without any business day has to end too.
        let never = TurkishCalendar(weekend: Set(TurkishDate.Weekday.allCases))
        #expect(throws: TurkishCalendar.UnknownYear(year: 2028)) { try never.adding(businessDays: 1, to: day("2025-01-01")) }
        #expect(try never.businessDays(from: day("2025-01-01"), to: day("2027-12-31")) == 0)
    }
}
