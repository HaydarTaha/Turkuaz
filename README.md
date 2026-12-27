# Turkuaz

[![Tests](https://github.com/HaydarTaha/Turkuaz/actions/workflows/tests.yml/badge.svg)](https://github.com/HaydarTaha/Turkuaz/actions/workflows/tests.yml)
[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FHaydarTaha%2FTurkuaz%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/HaydarTaha/Turkuaz)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FHaydarTaha%2FTurkuaz%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/HaydarTaha/Turkuaz)

Turkuaz is a Swift package that checks and formats what people type into Turkish apps: identity numbers (TCKN), tax numbers (VKN), IBANs, phone numbers and licence plates. It also knows the 81 provinces and their districts, writes addresses, calculates with lira, counts business days, gets i, ı, I and İ right, and sorts names in Turkish order.

[Türkçe](README.tr.md)

```swift
import Turkuaz

TCKN("10000000146")                 // valid
TCKN("10000000147")                 // nil, the last digit is wrong

let iban = TurkishIBAN("tr330006100519786457841326")
iban?.formatted                     // "TR33 0006 1005 1978 6457 8413 26"
iban?.bankCode                      // "00061"

let phone = PhoneNumber("+90 (532) 123 45 67")
phone?.formatted                    // "0532 123 45 67"
phone?.e164                         // "+905321234567"
phone?.kind                         // .mobile

let plate = LicensePlate("34abc123")
plate?.formatted                    // "34 ABC 123"
plate?.province.name                // "İstanbul"

let province = Province(plateCode: 34)
province?.name                      // "İstanbul"
province?.districts                 // 39 names, "Adalar" to "Zeytinburnu"
Province(name: "istanbul")          // the same province

District.all(named: "Ereğli")       // two districts, in Konya and in Zonguldak

let price = TurkishMoney("1.250,50")
price?.formatted                    // "₺1.250,50"
price?.words()                      // "bin iki yüz elli lira elli kuruş"

VKN("1234567890")                   // valid

"ışık istanbul".turkishUppercased() // "IŞIK İSTANBUL"
"İSTANBUL".turkishSearchKey()       // "istanbul", same as for "Istanbul"
```

Each of these can only be created from a valid value, so once you have a `TCKN` you don't need to check it again. They are all `Codable`, `Hashable` and `Sendable`. Most are stored as plain strings, and `Province` as its plate code.

From version 0.4.0 there are also `District` and `TurkishAddress`. They are stored as objects with their parts. The district of an address exists, but the street isn't checked, and the postal code isn't compared with the district. `TurkishMoney`, from version 0.5.0, is stored as a whole number of kuruş, and `TurkishDate`, from version 0.6.0, as text such as `2026-10-29`.

| What | Use | Guide |
| --- | --- | --- |
| Identity number (T.C. kimlik no) | `TCKN` | [Identity and tax numbers](Sources/Turkuaz/Turkuaz.docc/IdentityAndTaxNumbers.md) |
| Tax number (vergi kimlik no) | `VKN` | [Identity and tax numbers](Sources/Turkuaz/Turkuaz.docc/IdentityAndTaxNumbers.md) |
| IBAN | `TurkishIBAN` | [IBANs](Sources/Turkuaz/Turkuaz.docc/IBANs.md) |
| Phone number | `PhoneNumber` | [Phone numbers](Sources/Turkuaz/Turkuaz.docc/PhoneNumbers.md) |
| Licence plate | `LicensePlate` | [Licence plates](Sources/Turkuaz/Turkuaz.docc/LicensePlates.md) |
| Provinces and districts | `Province`, `District` | [Provinces and districts](Sources/Turkuaz/Turkuaz.docc/ProvincesAndDistricts.md) |
| Addresses and postal codes, from 0.4.0 | `TurkishAddress`, `PostalCode` | [Addresses](Sources/Turkuaz/Turkuaz.docc/Addresses.md) |
| Amounts in lira, from 0.5.0 | `TurkishMoney` | [Money](Sources/Turkuaz/Turkuaz.docc/Money.md) |
| Public holidays and business days, from 0.6.0 | `TurkishCalendar`, `TurkishDate` | [Holidays and business days](Sources/Turkuaz/Turkuaz.docc/HolidaysAndBusinessDays.md) |
| Turkish upper and lower case, sorting and search | `String` methods | [Turkish text](Sources/Turkuaz/Turkuaz.docc/TurkishText.md) |

## Sorting and dividing

From version 0.9.0, lists can follow the Turkish alphabet, and an amount can be divided without a rounding error on the way:

```swift
import Foundation

["Zonguldak", "İzmir", "Çorum"].sorted { $0.turkishPrecedes($1) }    // Çorum, İzmir, Zonguldak

// The price without 20% tax
TurkishMoney(kurus: 12_000).divided(by: Decimal(string: "1.2")!, rounding: .plain)?.formatted    // "₺100,00"
```

The order is the same on every device and on Linux. If you split an amount into equal parts, they are rounded, so together they can be a few kuruş more or less than the whole. [Money](Sources/Turkuaz/Turkuaz.docc/Money.md#split-an-amount) shows what to do.

## Public holidays

From version 0.6.0, `TurkishCalendar` knows the public holidays of 2025, 2026 and 2027.

```swift
let calendar = TurkishCalendar()
let date = TurkishDate(year: 2026, month: 10, day: 29)!

try TurkishCalendar.holidays(on: date).first?.name     // "Cumhuriyet Bayramı"
try calendar.isBusinessDay(date)                       // false
try calendar.adding(businessDays: 3, to: date)         // 2026-11-03
```

A day whose afternoon is a holiday, such as 28 October, counts as a business day unless you change that. For any other year it throws an error. It never guesses a religious holiday, and never says "not a holiday" for a year it doesn't know.

## Say what is wrong

From version 0.3.0, `init(validating:)` tells you why a value isn't valid. It accepts the same values as the examples above.

```swift
do {
    _ = try TCKN(validating: "1000000014")
} catch {
    print(error)                    // invalidLength
}
```

The error never contains the value. [Telling people what is wrong](Sources/Turkuaz/Turkuaz.docc/ValidationErrors.md) lists the reasons for each type.

## Install

In Xcode, choose File > Add Package Dependencies and paste `https://github.com/HaydarTaha/Turkuaz`.

Or add it to the dependencies in `Package.swift`:

```swift
.package(url: "https://github.com/HaydarTaha/Turkuaz", from: "0.9.1")
```

and to your target:

```swift
.product(name: "Turkuaz", package: "Turkuaz")
```

Turkuaz needs iOS 15, macOS 12, tvOS 15, watchOS 8 or visionOS 1, and Xcode 16. It has no dependencies.

The tests also run on Linux. [Compatibility](Docs/COMPATIBILITY.md) lists what was tested and what was only built.

The [documentation](https://swiftpackageindex.com/HaydarTaha/Turkuaz/documentation/turkuaz) is also on the Swift Package Index, but it can be for an older version. The guides linked above are always up to date.

### Try 1.0 early

1.0.0-rc.4 is a release candidate. It has the same code as 0.9.1, so you only need it if you want to help test 1.0. You have to ask for exactly this version:

```swift
.package(url: "https://github.com/HaydarTaha/Turkuaz", exact: "1.0.0-rc.4")
```

In Xcode, choose Exact Version and type `1.0.0-rc.4`. Change the line back when you are done, because `exact` never updates. [Release candidates](Docs/VERSIONING.md#release-candidates) has more, and [this form](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml) is the place to tell us how it went.

## Try it

Open `Example/TurkuazExample.xcodeproj` and run it. Type into any field to see whether the value is valid and what Turkuaz reads from it. It also has a whole form, and [Building a form](Sources/Turkuaz/Turkuaz.docc/Forms.md) explains how it works.

## Personal data

Printing a `TCKN`, `VKN`, `TurkishIBAN` or `PhoneNumber` shows a masked value such as `100********` or `0532 *** ** 67`, so they don't end up in your logs by accident. That also goes for `"\(phone)"`. Use `rawValue` when you need the whole thing, or `formatted` to show a phone number or an IBAN on screen. Encoding, `dump` and `Mirror` also give the whole value.

Before version 0.8.0, printing a `VKN` or a `PhoneNumber` showed all of it. [Moving to a newer version](Docs/MIGRATION.md#from-070-or-older-to-080) shows what to change.

Printing a `TurkishAddress` shows only its district and province. Printing a `LicensePlate` shows the whole plate.

From version 0.3.0, the error for a value that fails to decode doesn't contain it. Version 0.6.0 and older had one exception: an amount or plate code that comes as a number that isn't whole or is too large.

Everything runs on the device. Turkuaz never uses the network.

## What it can't tell you

A valid value is well formed. It doesn't mean that the person, company, account or vehicle exists.

- **Invoice placeholders** such as `11111111111` and `2222222222` are not valid numbers, so they return `nil`. If your app issues e-Arşiv invoices, allow them yourself.
- **Phone numbers** are checked against the official list of area codes. Any number starting with 5 is accepted, because new mobile ranges keep opening. `kind` tells you about the few that aren't mobile, such as 0570 to 0575 for machines. Of the numbers starting with 8 or 9, only the codes the regulator lists are accepted: 800, 811, 822, 850, 888, 898 and 900. Seven digit 444 numbers and short numbers such as 112 aren't covered.
- **Licence plates** cover the six layouts in the registration regulation, from `34 A 1234` to `34 ABC 123`. Police and diplomatic plates share those layouts, so they are accepted too. Military, protocol, name and work machine plates aren't covered.
- **Districts** are a list of names inside the package, as of 17 June 2026. Changes after that need a new version of Turkuaz.
- **Addresses** keep the street and building as they were typed. A postal code only has to have five digits and start with the plate code of a province. It isn't compared with the district. There is no list of neighbourhoods or postal codes, because the post doesn't allow copying its list without permission.
- **Amounts** are read the Turkish way, so `1.250` is one thousand two hundred and fifty, and `1.25` is an error. An amount in words follows the spelling rules, but that alone doesn't make a cheque or an invoice valid.
- **Holidays** are the ones in the law, for 2025 to 2027. Extra days that the government gives its employees aren't included, and banks, schools and courts can have their own calendars. It doesn't tell you who has to work or be paid on a day.
- **Bank names** aren't covered. `bankCode` on an IBAN gives only the code.

## Where the rules come from

- **IBANs:** the central bank's [communiqué 2008/6](https://www.resmigazete.gov.tr/eskiler/2008/10/20081010-8.htm) and its [2021 amendment](https://www.resmigazete.gov.tr/eskiler/2021/08/20210805-17.htm).
- **Phone numbers:** the regulator's [general numbering plan](https://www.btk.gov.tr/genel-numaralandirma-plani) and [area codes](https://www.btk.gov.tr/cografi-numaralar).
- **Licence plates:** the [vehicle registration regulation](https://www.mevzuat.gov.tr/MevzuatMetin/yonetmelik/7.5.24356.htm).
- **Provinces:** annex 6 of the same regulation.
- **Districts:** annex II of the [regulation on provincial administrators](https://www.mevzuat.gov.tr/MevzuatMetin/21.5.8610782.htm), with a few typos and old names corrected.
- **Addresses:** the post's [address instruction](https://www.lexpera.com.tr/mevzuat/tebligler/adres-standarti-uygulama-talimati-1) and its page at the [Universal Postal Union](https://www.upu.int/UPU/media/upu/PostalEntitiesFiles/addressingUnit/turEn.pdf).
- **Money:** the central bank's page about the [lira sign](https://www.tcmb.gov.tr/wps/wcm/connect/TR/TCMB+TR/Main+Menu/Banka+Hakkinda/Sikca+Sorulan+Sorular/TL+Simgesi), and the language institute's rules for [writing numbers](https://tdk.gov.tr/icerik/yazim-kurallari/sayilarin-yazilisi/).
- **Sorting:** [Unicode's rules for Turkish](https://github.com/unicode-org/cldr/blob/main/common/collation/tr.xml). I haven't found an official text about it.
- **Holidays:** [law 2429](https://www.mevzuat.gov.tr/MevzuatMetin/1.5.2429.pdf), and the education ministry's yearly circulars for the dates of the religious holidays. [Holidays](Docs/HOLIDAYS.md) has the link for each year.
- **Identity and tax numbers:** I haven't found an official text that explains their check digits, so Turkuaz uses the widely known calculations.

[Data sources](Docs/DATA_SOURCES.md) has the details, with dates and what each source allows.

If you spot a rule that is wrong or out of date, please open an issue. [Contributing](CONTRIBUTING.md) explains how to send a fix, and the [changelog](CHANGELOG.md) lists what changed in each version.

## Questions and updates

- [Questions](Docs/FAQ.md) has short answers, and says how to get help.
- [Moving to a newer version](Docs/MIGRATION.md) shows what to change for 0.8.0, where a printed phone number or tax number is masked, and for 0.7.0, where a plate's `province` is a `Province`. It also lists old saved values that no longer open.
- [Versions and promises](Docs/VERSIONING.md) says what can change in an update, and which risks we know of.
- Did you try it? [Tell us how it went](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml), also if everything worked. Please use made up values only.

## License

MIT
