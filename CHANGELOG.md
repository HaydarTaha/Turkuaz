# Changelog

Versions follow [semantic versioning](https://semver.org). Before 1.0, a breaking change goes into a new minor version. A rule that becomes stricter because the old one was wrong goes into a patch, and is listed here.

## Unreleased

Nothing yet.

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
