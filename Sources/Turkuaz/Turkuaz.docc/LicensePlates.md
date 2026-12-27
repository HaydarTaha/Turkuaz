# Checking Turkish licence plates

Validate and format a licence plate from Türkiye in Swift, and find its province.

## Overview

A plate has a province code, one to three letters, and then digits.

```swift
import Turkuaz

let plate = LicensePlate("34abc123")
plate?.formatted       // "34 ABC 123"
plate?.province.name   // "İstanbul"
plate?.provinceCode    // 34
plate?.letters         // "ABC"
plate?.number          // "123"
```

Spaces and hyphens are ignored. Plates have a plain I and never İ, so every kind of i is read as I:

```swift
LicensePlate("34 ık 123")?.formatted    // "34 IK 123"
```

### The province

`province` is a ``Province``, so you can go on to its districts, or compare it with the province of an address:

```swift
if let plate = LicensePlate("34 ABC 123") {
    District.all(in: plate.province)                          // the 39 districts of İstanbul
    plate.province == PostalCode("34000")?.province           // true
}
```

Before 0.7.0, `province` was the name as a `String`. [Moving to a newer version](https://github.com/HaydarTaha/Turkuaz/blob/main/Docs/MIGRATION.md) shows what to change.

### Accepted layouts

| Letters | Digits | Examples |
| --- | --- | --- |
| 1 | 4 or 5 | `34 A 1234`, `34 A 12345` |
| 2 | 3 or 4 | `34 AB 123`, `34 AB 1234` |
| 3 | 2 or 3 | `34 ABC 12`, `34 ABC 123` |

### When you get nil

- The province code isn't between 01 and 81.
- It has Q, W, X or a Turkish letter such as Ç.
- The number of digits doesn't fit the number of letters.
- All the digits are zero.

### What it can't tell you

Printing the value shows the whole plate, unlike a ``PhoneNumber``, a ``TurkishIBAN`` or an identity number. There is no `masked`, so keep plates out of your logs yourself.

A valid plate is well formed. It doesn't mean that the vehicle exists. Police and diplomatic plates share these layouts, so they are accepted too. Military, protocol, name and work machine plates aren't covered.

The layouts come from article 34 of the [vehicle registration regulation](https://www.mevzuat.gov.tr/MevzuatMetin/yonetmelik/7.5.24356.htm).
