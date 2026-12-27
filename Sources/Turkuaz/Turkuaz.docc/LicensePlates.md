# Checking Turkish licence plates

Validate and format a licence plate from Türkiye in Swift, and find its province.

## Overview

A plate has a province code, one to three letters, and then digits.

```swift
import Turkuaz

let plate = LicensePlate("34abc123")
plate?.formatted       // "34 ABC 123"
plate?.provinceCode    // 34
plate?.province        // "İstanbul"
plate?.letters         // "ABC"
plate?.number          // "123"
```

Spaces and hyphens are ignored. Plates have a plain I and never İ, so every kind of i is read as I:

```swift
LicensePlate("34 ık 123")?.formatted    // "34 IK 123"
```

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

A valid plate is well formed. It doesn't mean that the vehicle exists. Police and diplomatic plates share these layouts, so they are accepted too. Military, protocol, name and work machine plates aren't covered.

The layouts come from article 34 of the [vehicle registration regulation](https://www.mevzuat.gov.tr/MevzuatMetin/yonetmelik/7.5.24356.htm).
