/// A public holiday in Turkey, on one day. A holiday of three days and a half is four of these.
public struct PublicHoliday: Hashable, Sendable {
    /// Which holiday it is. A new law can add one, so this isn't an `enum` that a `switch` could cover completely.
    public struct Kind: RawRepresentable, Hashable, Sendable {
        /// The name used in code, for example `victoryDay`.
        public let rawValue: String

        /// Creates a kind that may be unknown to this version of Turkuaz. Use the constants below instead.
        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        /// 1 January
        public static let newYear = Kind(rawValue: "newYear")
        /// 23 April
        public static let nationalSovereignty = Kind(rawValue: "nationalSovereignty")
        /// 1 May
        public static let labourDay = Kind(rawValue: "labourDay")
        /// 19 May
        public static let youthAndSports = Kind(rawValue: "youthAndSports")
        /// 15 July
        public static let democracyAndUnity = Kind(rawValue: "democracyAndUnity")
        /// 30 August
        public static let victoryDay = Kind(rawValue: "victoryDay")
        /// 29 October, and the afternoon before
        public static let republicDay = Kind(rawValue: "republicDay")
        /// Three days, and the afternoon before
        public static let ramazanBayrami = Kind(rawValue: "ramazanBayrami")
        /// Four days, and the afternoon before
        public static let kurbanBayrami = Kind(rawValue: "kurbanBayrami")
    }

    /// The day it falls on.
    public let date: TurkishDate
    /// Which holiday it is.
    public let kind: Kind
    /// The name in Turkish, for example `Zafer Bayramı`, or `Ramazan Bayramı arifesi` for the day before.
    public let name: String
    /// Whether the holiday only starts at 13:00 on this day.
    public let isHalfDay: Bool
}

// MARK: - Data

extension PublicHoliday {
    /// The years that `religious` has every date for.
    static let coveredYears = 2025...2027

    /// The first full day of each religious holiday. `Docs/HOLIDAYS.md` says where these come from and how to add a year. Never calculate one.
    private static let religious: [(kind: Kind, first: TurkishDate)] = [
        (.ramazanBayrami, TurkishDate(uncheckedYear: 2025, month: 3, day: 30)),
        (.kurbanBayrami, TurkishDate(uncheckedYear: 2025, month: 6, day: 6)),
        (.ramazanBayrami, TurkishDate(uncheckedYear: 2026, month: 3, day: 20)),
        (.kurbanBayrami, TurkishDate(uncheckedYear: 2026, month: 5, day: 27)),
        (.ramazanBayrami, TurkishDate(uncheckedYear: 2027, month: 3, day: 9)),
        (.kurbanBayrami, TurkishDate(uncheckedYear: 2027, month: 5, day: 16)),
    ]

    /// Law 2429, as it has been since 29 October 2016. An earlier year would need its own list.
    private static let fixed: [(kind: Kind, month: Int, day: Int, name: String)] = [
        (.newYear, 1, 1, "Yılbaşı"),
        (.nationalSovereignty, 4, 23, "Ulusal Egemenlik ve Çocuk Bayramı"),
        (.labourDay, 5, 1, "Emek ve Dayanışma Günü"),
        (.youthAndSports, 5, 19, "Atatürk'ü Anma ve Gençlik ve Spor Bayramı"),
        (.democracyAndUnity, 7, 15, "Demokrasi ve Milli Birlik Günü"),
        (.victoryDay, 8, 30, "Zafer Bayramı"),
        (.republicDay, 10, 29, "Cumhuriyet Bayramı"),
    ]

    /// Every holiday in the covered years, from the first day to the last.
    static let all: [PublicHoliday] = {
        var holidays = coveredYears.flatMap { year in
            fixed.map { PublicHoliday(date: TurkishDate(uncheckedYear: year, month: $0.month, day: $0.day), kind: $0.kind, name: $0.name, isHalfDay: false) }
                + [PublicHoliday(date: TurkishDate(uncheckedYear: year, month: 10, day: 28), kind: .republicDay, name: "Cumhuriyet Bayramı", isHalfDay: true)]
        }
        for (kind, first) in religious {
            let (name, length) = kind == .ramazanBayrami ? ("Ramazan Bayramı", 3) : ("Kurban Bayramı", 4)
            holidays += (-1..<length).compactMap { offset in
                first.adding(days: offset).map { PublicHoliday(date: $0, kind: kind, name: offset < 0 ? "\(name) arifesi" : name, isHalfDay: offset < 0) }
            }
        }
        return holidays.sorted { ($0.date, $0.kind.rawValue) < ($1.date, $1.kind.rawValue) }
    }()

    static let byDate = Dictionary(grouping: all, by: \.date)
}
