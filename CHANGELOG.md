# Changelog

Versions follow [semantic versioning](https://semver.org). [Versions and promises](Docs/VERSIONING.md) says what a new version can change.

## Unreleased

Nothing yet.

## 1.0.0 - 2026-12-28

**You have to change the line in your project to get this version.** `from: "0.9.1"` doesn't install it, and neither does `exact:` with a release candidate:

```swift
.package(url: "https://github.com/HaydarTaha/Turkuaz", from: "1.0.0")
```

If another package in your project uses Turkuaz, that package has to change its line first.

The code is the same as in 0.9.1 and 1.0.0-rc.4, so nothing else changes if you come from one of them. If you come from an older version, read [Moving to a newer version](Docs/MIGRATION.md) first. From 0.7.0 or older, printed phone numbers and tax numbers change, and the compiler doesn't tell you.

### What 1.0 promises

- Nothing public is removed or changed before 2.0.0. Something new can in rare cases need a small change in your code.
- Values saved by 1.0.0 keep the form they are stored in.
- `ValidationError` gets no new cases before 2.0.0.
- A rule that becomes stricter goes into a minor version, with a note about the saved values that no longer open.
- Printing a `TCKN`, `VKN`, `TurkishIBAN`, `PhoneNumber` or `TurkishAddress` never shows all of it.

[Versions and promises](Docs/VERSIONING.md) has the details.

### What you should know

- As far as we know, no independent developer has used Turkuaz yet. It's also very new: the first version came out on 26 December 2026.
- `TurkishCalendar` covers 2025 to 2027. For 2028 it throws an error until there is a new version, and your app has to install that one. Bills in parliament want to make 21 March (Nevruz) a holiday. If one becomes law, the days for 2027 need a new version too.
- We found no official source for the check digits of the identity number and the tax number.
- The tests ran on macOS, Linux, an iOS simulator and one iPhone. For tvOS, watchOS and visionOS it was only built.

[Known risks](Docs/VERSIONING.md#known-risks) has the whole list. If you try it, please [tell us how it went](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml), also if everything worked.

## 1.0.0-rc.4 - 2026-12-28

The fourth release candidate, so that people can try 1.0 before it's final. The code of the library is the same as in 0.9.1. If nobody finds a bug, 1.0.0 will have the same code too.

Swift Package Manager doesn't install it by itself. [Release candidates](Docs/VERSIONING.md#release-candidates) shows how to ask for it.

### Since 1.0.0-rc.3

- **Some characters have another place in a sorted list** ([0.9.1](#091---2026-12-28)). This only matters for spaces, punctuation and currency signs that are rare in Turkish.

If you come from an older candidate, read what changed since [rc.2](#since-100-rc2) and [rc.1](#since-100-rc1) too.

What 1.0 will promise is [the same as for rc.2](#what-10-will-promise). [Versions and promises](Docs/VERSIONING.md) has the details and the known risks. What to try is [the same as for rc.3](#what-to-try-in-this-one). Nobody outside the project has told us yet that they use it.

## 0.9.1 - 2026-12-28

Fixes what an outside review of 1.0.0-rc.3 found. You don't have to change your code, unless you followed one of the two guides that are corrected below.

### Fixed

- **`turkishPrecedes(_:)` puts some characters in another place than before.** All spaces now share the first place, and all punctuation and currency signs come before the digits. Until now, some of them came after the letters: two spaces (U+1680 and U+3000), and punctuation and currency signs that are rare in Turkish, such as `、` and `＄`. Everything else keeps its place. If you have saved a list in sorted order and it has such characters in it, sort it again. [Turkish text](Sources/Turkuaz/Turkuaz.docc/TurkishText.md#sort) now says exactly what happens to every kind of character.

### Documentation

- **If you copied the `split` example for money, replace it.** With negative amounts, one part could get the wrong sign: -1 kuruş into 3 became -1, -1 and 1. The parts could also be uneven: 2 kuruş into 5 became 0, 0, 0, 0 and 2. [The new one](Sources/Turkuaz/Turkuaz.docc/Money.md#split-an-amount) gives parts that differ by one kuruş at most.
- **If you followed the advice about counting the first day as a business day, check it.** "Add 1" is wrong when you count backwards. [The guide](Sources/Turkuaz/Turkuaz.docc/HolidaysAndBusinessDays.md#count-business-days) now has a function for it.
- The guide about errors lists when a `DecodingError` has no `underlyingError`.
- The README no longer says that every type is only created from a valid value. The street of a `TurkishAddress` isn't checked, and its postal code isn't compared with the district.

## 1.0.0-rc.3 - 2026-12-27

The third release candidate, so that people can try 1.0 before it's final. The code of the library is the same as in 0.9.0. If nobody finds a bug, 1.0.0 will have the same code too.

Swift Package Manager doesn't install it by itself. [Release candidates](Docs/VERSIONING.md#release-candidates) shows how to ask for it.

### Since 1.0.0-rc.2

- **Turkish sorting and exact division of money** ([0.9.0](#090---2026-12-27)). Both are new functions, so you don't have to change your code.

If you come from 1.0.0-rc.1, read [what changed since then](#since-100-rc1) too. A printed phone number or tax number now has stars in it.

What 1.0 will promise is [the same as for rc.2](#what-10-will-promise). [Versions and promises](Docs/VERSIONING.md) has the details and the known risks. Nobody outside the project has told us yet that they use it.

### What to try in this one

- Sort a list of your own with `turkishPrecedes(_:)`, and take tax out of your own prices with `divided(by:rounding:)`.
- Everything in [the list for rc.2](#what-to-try): an update from an older version, values that your app has saved, a real device or an old system, and a library that others depend on.

Then [tell us how it went](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml), also if everything worked. Please use made up values only.

## 0.9.0 - 2026-12-27

Two additions before 1.0. Nothing else changes, so you don't have to change your code.

**This version is newer than 1.0.0-rc.2, although its number is lower.** The candidates don't have these two functions. If you use one, change the line to `from: "0.9.0"`. The next candidate will be 1.0.0-rc.3.

### Added

- `turkishPrecedes(_:)` on `String` sorts in the order of the Turkish alphabet: `names.sorted { $0.turkishPrecedes($1) }` puts Çorum before Denizli, and not after Zonguldak. The order is the same on every device and platform. [Turkish text](Sources/Turkuaz/Turkuaz.docc/TurkishText.md#sort) lists where digits, spaces, accents and capital letters go.
- `divided(by:rounding:)` on `TurkishMoney` divides exactly and rounds once, for example by `1.2` to take 20% tax out of a price. It returns `nil` for zero and for results that don't fit.

### Documentation

- The guide about money also shows how to split an amount without losing a kuruş.

## 1.0.0-rc.2 - 2026-12-27

The second release candidate, so that people can try 1.0 before it's final. The code of the library is the same as in 0.8.1. If nobody finds a bug, 1.0.0 will have the same code too.

Swift Package Manager doesn't install it by itself. [Release candidates](Docs/VERSIONING.md#release-candidates) shows how to ask for it.

### Since 1.0.0-rc.1

- **Printing hides phone and tax numbers** ([0.8.0](#080---2026-12-27)). A printed `PhoneNumber` or `VKN` now has stars in it, also in `"\(phone)"`. If you come from rc.1, read [what to change](Docs/MIGRATION.md#from-070-or-older-to-080) first. Phone numbers are also read in more ways, and spaces and line breaks around a value are ignored.
- **Money is rounded exactly** ([0.8.1](#081---2026-12-27)). An amount times a rate with many digits could be one kuruş off.

### What 1.0 will promise

- Nothing public is removed or changed in 1.x. Something new can in rare cases need a small change in your code.
- Values saved by 1.0.0 keep the form they are stored in.
- `ValidationError` gets no new cases in 1.x.
- A rule that becomes stricter goes into a minor version, with a note about the saved values that no longer open.
- Printing a `TCKN`, `VKN`, `TurkishIBAN`, `PhoneNumber` or `TurkishAddress` never shows all of it.

[Versions and promises](Docs/VERSIONING.md) has the details and the known risks. Nobody outside the project has told us yet that they use it.

### What to try

- Update a project that uses an older version. [Moving to a newer version](Docs/MIGRATION.md) lists what can go wrong.
- Open values that your app has already saved.
- Run it on a real device, on tvOS, watchOS or visionOS, or on an old system such as iOS 15. We have only tried rc.1 on one iPhone, and none of the others.
- Use it in a library that other projects depend on.

Then [tell us how it went](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml), also if everything worked. Please use made up values only.

## 0.8.1 - 2026-12-27

### Fixed

- `multiplied(by:rounding:)` of `TurkishMoney` rounds the exact product. Since 0.5.0, `Decimal` first cut the product off after about 38 digits, so `.bankers`, `.up` and `.down` could give an amount that was one kuruş off. For example, 6310305856 kuruş times `0.81113373025068152893031497457735905979` with `.up` gave 5118501928 kuruş, and now gives 5118501929. It only happened with rates of many digits, such as the result of a division. `.plain` wasn't affected on Apple platforms. If you saved such amounts, calculate them again.

### Documentation

- The guide about money shows how to take tax out of a price. Multiplying by `1 / 1.2` isn't exact, and makes one in six amounts one kuruş too low.
- The texts about addresses and holidays say more clearly that a postal code isn't compared with the district, that a day with a holiday in the afternoon counts as a business day unless you change it, that `extraDaysOff` can't add a year, and that counting from December 2027 into January 2028 throws.

## 0.8.0 - 2026-12-27

**Printing a phone number or a tax number now hides most of it. Your code still compiles, so check it before you update.** [Moving to a newer version](Docs/MIGRATION.md#from-070-or-older-to-080) shows how to find the places.

| Old code | Before | Now | Write this |
| --- | --- | --- | --- |
| `"\(phone)"`, `Text("\(phone)")` | `0532 123 45 67` | `0532 *** ** 67` | `phone.formatted` |
| `"\(vkn)"` | `1234567890` | `123*******` | `vkn.rawValue` |

A wrong label is the harmless case. If your app puts the printed value into a link, a request, a file or a dictionary key, that now has stars in it, and different numbers can end up under the same key.

This version comes after 1.0.0-rc.1, although its number is lower. A review of rc.1 led to most of these changes. If you use rc.1, change the line to `from: "0.8.0"`.

### Changed

- **Breaking:** `description` of `PhoneNumber` and `VKN` is the same as `masked`, as in `TCKN` and `TurkishIBAN`, so that the numbers don't end up in logs. `rawValue`, `formatted`, `e164`, comparing and the stored form are the same as before. A `LicensePlate` is still printed in full.
- `PhoneNumber` also reads a 0 after the country code and a plus inside the parentheses, as in `+90 (0312) 345 67 89` and `(+90 312) 345 67 89`. Official pages write numbers like that.
- Spaces and line breaks around a value are ignored in every type that reads what people type. Before, a line break at the end of copied text made most of them fail. `TurkishDate` stays strict.

### Fixed

- `kind` of a `PhoneNumber` that starts with 570 to 575 is `nonGeographic`. It was `mobile`, but the regulator gives these codes to lines between machines. The numbers are still accepted, and stored the same way.
- An empty `LicensePlate` throws `invalidLength`, like the other types. It was `invalidFormat`.

### Documentation

- The section about 1.0.0-rc.1 below promised too much: that all code keeps compiling. [Versions and promises](Docs/VERSIONING.md) now says what we can keep.
- The guides explain what to send to a server for a phone number, and what happens when a server sends lira.
- The tests of 1.0.0-rc.1 passed on an iPhone.
- The README no longer asks you to try 1.0.0-rc.1. That part comes back with the next candidate.

## 1.0.0-rc.1 - 2026-12-27

A release candidate, so that people can try 1.0 before it's final. The code of the library is the same as in 0.7.0. If nobody finds a bug, 1.0.0 will have the same code too.

Swift Package Manager doesn't install it by itself. [Trying a release candidate](Docs/VERSIONING.md#release-candidates) shows how to ask for it.

### What 1.0 will promise

- Nothing public is removed or changed in 1.x. Something new can in rare cases need a small change in your code, such as in a `switch` that lists every `TurkishMoney.Style`.
- Values saved by 1.0.0 keep the form they are stored in.
- `ValidationError` gets no new cases in 1.x.
- A rule that becomes stricter goes into a minor version, with a note about the saved values that no longer open.

[Versions and promises](Docs/VERSIONING.md) has the details and the known risks. Nobody outside the project has given feedback yet.

### What to try

- Update a project that uses an older version. [Moving to a newer version](Docs/MIGRATION.md) lists what can go wrong.
- Open values that your app has already saved.
- Run it on a real device, on tvOS, watchOS or visionOS, or on an old system such as iOS 15. We haven't.
- Use it in a library that other projects depend on.

Then [tell us how it went](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml), also if everything worked. Please use made up values only.

### Added

- A form for feedback.

## 0.7.0 - 2026-12-27

One change can stop your code from compiling. [Moving to a newer version](Docs/MIGRATION.md#from-061-or-older-to-070) has the old and new code side by side, and lists the code that still compiles but does something else.

### Changed

- **Breaking:** `province` of a `LicensePlate` is now a `Province`, as in the other types. It was the name as a `String`. Use `province.name` for that. Plates are stored the same way as before.
- [Versions and promises](Docs/VERSIONING.md) now says that `ValidationError` gets no new cases from 1.0 on, until 2.0.

### Deprecated

- `LicensePlate.provinces`. Use `Province.all.map(\.name)`. It still works.

## 0.6.1 - 2026-12-27

Nothing that worked in 0.6.0 changes.

### Added

- Every public name has a description in Xcode.
- A guide for building a form, and a form in the example app.
- A [page about moving from an old version](Docs/MIGRATION.md), with the saved values that no longer open.
- [Versions and promises](Docs/VERSIONING.md), with the known risks, and answers to [common questions](Docs/FAQ.md).

### Fixed

- When a `TurkishMoney` or a `Province` is decoded from a number that isn't whole or is too large, the error no longer contains that number.
- The compatibility page said that the newest version was built for Android and Wasm. Only 0.1.2 was.

## 0.6.0 - 2026-12-27

Nothing that worked in 0.5.0 changes.

### Added

- `TurkishCalendar`, with the public holidays and half days of 2025, 2026 and 2027. It checks, counts and adds business days, with your own weekend and days off. Any other year throws `UnknownYear`.
- `TurkishDate`, a day without a time, so a device's time zone can't move a holiday.
- A guide about holidays, and `Docs/HOLIDAYS.md` with the sources and the steps for adding a year.

## 0.5.0 - 2026-12-27

Nothing that worked in 0.4.0 changes.

### Added

- `TurkishMoney`, an exact amount of lira counted in kuruş. It reads and writes amounts the Turkish way, also in words. Calculations return `nil` instead of crashing when a result is too large.
- A guide about money, and `Docs/MONEY.md` with the reasons behind it.

## 0.4.0 - 2026-12-27

Nothing that worked in 0.3.0 changes.

### Added

- `District`, a district together with its province. `Province.districts` still gives plain names.
- `TurkishAddress`, which writes an address the way the post asks. Printing it shows only the district and province.
- `PostalCode`, which checks for five digits that start with the plate code of a province.
- Guides for provinces and districts, and for addresses.
- `Scripts/update_districts.py`, which rebuilds the district list from the official page. It isn't part of the package that apps use.

## 0.3.0 - 2026-12-27

### Added

- `init(validating:)` on `TCKN`, `VKN`, `TurkishIBAN`, `PhoneNumber`, `LicensePlate` and `Province`. It accepts the same values as before, and throws a `ValidationError` that says what is wrong with the others.
- `masked` on `VKN` and `PhoneNumber`. Printing them still shows the whole number.
- A guide about telling people what is wrong.

### Changed

- The error for a value that fails to decode no longer contains that value.
- The tests also run on an iOS simulator for every change.

### Fixed

- `LicensePlate` no longer accepts letters and digits with an extra accent mark on them. If you stored such a plate, decoding it now fails.

## 0.2.1 - 2026-12-27

Some values that 0.2.0 accepted now return `nil`, and stored copies of them fail to decode.

### Fixed

- `Province` no longer crashes on `Int.min`, also when it comes from JSON.
- `TurkishIBAN` rejects the check digits 00, 01 and 99, which are never given out.
- `PhoneNumber` accepts only the codes starting with 8 or 9 that the regulator lists.

## 0.2.0 - 2026-12-27

### Added

- `Province`, with the 81 provinces and their 973 districts.
- A guide for each type, and a Turkish page.

### Changed

- The tests also run on Linux.

## 0.1.2 - 2026-12-26

### Fixed

- `TurkishIBAN` rejects IBANs whose reserved digit isn't zero. Stored copies of them fail to decode.

## 0.1.1 - 2026-12-26

### Added

- Documentation and badges for the Swift Package Index.

## 0.1.0 - 2026-12-26

First version, with `TCKN`, `VKN`, `TurkishIBAN`, `PhoneNumber`, `LicensePlate` and the Turkish text methods.
