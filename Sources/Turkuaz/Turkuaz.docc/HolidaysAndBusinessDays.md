# Holidays and business days

Look up Turkey's public holidays and count business days in Swift.

## Overview

``TurkishCalendar`` knows the public holidays of **2025, 2026 and 2027**, with their half days. It needs Turkuaz 0.6.0 or later.

```swift
import Turkuaz

let republicDay = TurkishDate(year: 2026, month: 10, day: 29)!
try TurkishCalendar.holidays(on: republicDay).first?.name    // "Cumhuriyet Bayramı"

for holiday in try TurkishCalendar.holidays(in: 2026) {
    print(holiday.date, holiday.name, holiday.isHalfDay ? "from 13:00" : "all day")
}

let calendar = TurkishCalendar()
try calendar.isBusinessDay(republicDay)                      // false
try calendar.adding(businessDays: 3, to: republicDay)        // 2026-11-03
```

### Years it doesn't know

The dates of Ramazan Bayramı and Kurban Bayramı are published for each year, and Turkuaz never calculates them. For a year without verified dates, every function throws ``TurkishCalendar/UnknownYear``. That also happens when you count or add business days and reach such a year, so it never says "not a holiday" about a year it doesn't know.

```swift
do {
    _ = try TurkishCalendar.holidays(in: 2028)
} catch {
    print("No holidays for \(error.year)")    // "No holidays for 2028"
}

TurkishCalendar.coveredYears                  // 2025...2027
```

New years come with new versions of Turkuaz, so an app has to be updated to know them. The same goes for a new law that changes the holidays of a year it already knows.

### Dates without a time

A holiday belongs to a day, not to a moment. ``TurkishDate`` is a day on the Gregorian calendar, and the device's time zone can't move it. It's stored as text such as `2026-10-29`.

When you start from a `Date`, you get the day it is in Turkey at that moment, in the time zone Europe/Istanbul:

```swift
import Foundation

let today = TurkishDate(Date())
today?.weekday                       // for example .tuesday
today?.adding(days: 7)               // a week later
today?.startOfDay                    // a `Date` again, midnight in Turkey
```

A date picker returns a moment in the device's own time zone. If people outside Turkey use your app, set the picker's time zone to ``TurkishDate/timeZone``, or read the day, month and year from the picker's calendar and use `TurkishDate(year:month:day:)`.

### Count business days

The start is never counted, and the end is. From a Monday to the Friday after it is 4 days.

```swift
let calendar = TurkishCalendar()
let monday = TurkishDate(year: 2026, month: 11, day: 2)!
let friday = TurkishDate(year: 2026, month: 11, day: 6)!

try calendar.businessDays(from: monday, to: friday)    // 4
try calendar.businessDays(from: friday, to: monday)    // -4
try calendar.adding(businessDays: 4, to: monday)       // the same Friday
try calendar.adding(businessDays: -4, to: friday)      // the same Monday
```

To count the start as well, move the result one further from zero if the start is a business day. That is 1 more when the end is later, and 1 less when it's earlier, because that result is negative. If both days are the same, the result is 0, and with the start it's 1:

```swift
let calendar = TurkishCalendar()
let monday = TurkishDate(year: 2026, month: 11, day: 2)!
let friday = TurkishDate(year: 2026, month: 11, day: 6)!

func businessDays(including start: TurkishDate, to end: TurkishDate) throws -> Int {
    let count = try calendar.businessDays(from: start, to: end)
    guard try calendar.isBusinessDay(start) else { return count }
    return end < start ? count - 1 : count + 1
}

try businessDays(including: monday, to: friday)    // 5
try businessDays(including: friday, to: monday)    // -5
try businessDays(including: monday, to: monday)    // 1
```

Adding zero business days gives the start itself, also when that is a holiday.

### Choose your own rules

By default Saturday and Sunday are free, and a day whose afternoon is a holiday is a business day. You can change both, and add your own days off:

```swift
let shop = TurkishCalendar(
    weekend: [.sunday],
    halfDays: .off,
    extraDaysOff: [TurkishDate(year: 2026, month: 10, day: 30)!]
)
```

There are three half days a year: 28 October and the day before each religious holiday. The holiday starts at 13:00 on those days. To count them as half, take the average of a count with `halfDays: .worked` and one with `halfDays: .off`.

### What it leaves out

- **Administrative leave.** The government often gives its employees extra days between a holiday and a weekend. Those aren't public holidays in the law. Add the ones that matter to you as `extraDaysOff`.
- **Saturdays after a holiday.** The law also closes public offices on the Saturday after a holiday that ends on a Friday evening. This only matters if Saturday is a working day for you. Turkuaz doesn't add it.
- **Banks, the stock exchange, schools and courts.** They can have their own calendars.

Turkuaz doesn't tell you who has to work or be paid on a day. Check the law or your contract for that.
