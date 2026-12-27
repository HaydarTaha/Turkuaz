# Versions and promises

Turkuaz follows [semantic versioning](https://semver.org). This page says what that means for its code, its rules and its yearly data. What it says about 1.0 is a promise that starts with version 1.0.0.

## What a version number tells you

| | Now, before 1.0 | From 1.0 |
| --- | --- | --- |
| Something public is removed or changed | A new minor version, such as 0.7.0 | A new major version, such as 2.0.0 |
| Something new in the public API | Minor | Minor |
| Holidays for one more year | Minor | Minor |
| New provinces, districts or phone codes | Minor | Minor |
| A rule becomes stricter because it was wrong, so a saved value may no longer open | Patch, with a note | Minor, with a note |
| A wrong holiday date | Patch, with a note | Patch, with a note |
| A crash, or personal data in an error | Patch | Patch |

A higher minimum version of iOS, another platform or Swift counts as such a change too.

Something new can in rare cases need a small change in your code, even in a minor version. For example, `let f = TurkishMoney.multiplied(by:)` stops compiling if there is ever a second `multiplied(by:)` for another type of number, because Swift can't tell which one you mean.

Swift Package Manager installs new minor and patch versions by itself with `from:`. If your app must not get new rules or dates without a review, use `exact:` and read the [changelog](../CHANGELOG.md) before each update.

## Release candidates

A version such as `1.0.0-rc.4` is a trial of the version before the hyphen. It can still change, so don't ship an app with it unless you have tested it yourself.

The one to try now is `1.0.0-rc.4`. It has the same code as 0.9.1. Don't use the older candidates any more. They are older than 0.9.1, although their numbers are higher. `1.0.0-rc.3` sorts some rare characters in the wrong place, `1.0.0-rc.2` and `1.0.0-rc.1` have no sorting and no division, and `1.0.0-rc.1` still prints phone numbers and tax numbers in full.

Swift Package Manager treats these versions differently. We tried this on 27 December 2026 with Swift 6.4, in a local copy with made up tags:

| You write | You get |
| --- | --- |
| `from: "0.9.1"` | Never a release candidate, and never 1.0.0. You have to change the line for 1.0. |
| `exact: "1.0.0-rc.4"` | Only this one, also after 1.0.0 is out |
| `from: "1.0.0-rc.4"` | The next candidates and then 1.0.0, but later on also trial versions such as `1.2.0-beta.1` |
| `from: "1.0.0"` | An error until 1.0.0 is out |

If a library in your project asks for `from: "0.9.1"`, your app can't use 1.0.0-rc.4 or 1.0.0 at the same time. The library has to change its line first.

## What stays the same

- **Saved values.** Each type keeps the form it's stored in. [Compatibility](COMPATIBILITY.md#stored-values) lists them.
- **District names.** They are part of the stored value. If a district gets a new name, the old one has to keep opening. This hasn't happened yet.
- **Personal data.** Printing a `TCKN`, `VKN`, `TurkishIBAN`, `PhoneNumber` or `TurkishAddress` never shows all of it, and errors never contain the value. A `LicensePlate` is printed in full.

These can change in any version: the words of an error's description, the order of the checks when several things are wrong, and how fast something is.

## Enums

A new case breaks every `switch` that lists all of them, so each public enum needs a rule.

| Enum | Can it get new cases? |
| --- | --- |
| `ValidationError` | Before 1.0, yes, so keep a `default`. From 1.0 on, not before a new major version. |
| `PhoneNumber.Kind` | Not before a new major version. `nonGeographic` is for everything that is neither a mobile number nor a landline. |
| `TurkishDate.Weekday` | No. |
| `TurkishCalendar.HalfDays` | Not before a new major version. |
| `TurkishMoney.Style` | Yes, in a minor version. You pass it in and never get it back, so there is no reason to `switch` over it. |

`PublicHoliday.Kind` isn't an enum, because a new law can add a holiday. Compare it with `==`, and keep a `default` if you `switch` over it.

## Deprecated

These still work, but the compiler warns about them. They can only disappear in a new major version.

| Deprecated | Use instead | Since |
| --- | --- | --- |
| `LicensePlate.provinces` | `Province.all.map(\.name)` | 0.7.0 |

## Holidays

A new year comes in a minor version, usually in the summer, after the ministry has published its calendar. [Holidays](HOLIDAYS.md#adding-a-year) explains how. An app that isn't updated gets `UnknownYear` for the new year, and not a wrong answer.

Years that are already covered stay. If the law or a date changes after a release, a new version corrects it and the changelog says which days are different. Until an app has that version, it gets the old answer.

## Known risks

As of 27 December 2026. We would rather say these now than after 1.0.

- **Nobody else has checked it yet.** No independent developer has used it or given feedback, as far as we know. All tests and trial apps were written by the project itself. A separate AI session that had no part in the project reviewed 1.0.0-rc.1, and 0.8.0 fixes what it found. Two later reviews led to 0.8.1 and 0.9.1, but we don't know who did them. None of that replaces a person who uses it in an app.
- **It's very new.** The first version came out on 26 December 2026, and addresses, money and holidays one day later. No version has been used for long, as far as we know.
- **One maintainer.** If the project stops, nobody adds the next year of holidays or a new area code.
- **The holidays end with 2027.** For 2028, `TurkishCalendar` throws until the app has a newer version. That can start in December 2027, when an app counts business days into January. An app that isn't updated has to handle that error.
- **A new holiday may come.** Bills in parliament want to add 21 March (Nevruz). If one becomes law, the days we already have for 2027 can be wrong until there is a new version.
- **Two rules have no official source.** We found no official text for the check digits of the identity number and the tax number. Turkuaz uses the widely known calculations.
- **Rules can change without notice.** The regulators don't tell us when they open a new phone code or change a district. Until someone notices, a valid value can be refused.
- **Old systems weren't tried.** The minimum versions, such as iOS 15, are only checked by the compiler. tvOS, watchOS and visionOS were only built.
- **The sources are read by developers, not lawyers.** That goes for the rules and for what may be copied.
- **`ValidationError` is a common name.** Apple's ArgumentParser has one too. A file that imports both has to write `Turkuaz.ValidationError` in some places.
