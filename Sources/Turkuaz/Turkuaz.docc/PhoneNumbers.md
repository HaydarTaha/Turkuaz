# Checking Turkish phone numbers

Read a phone number from Türkiye however it was typed, and format it in Swift.

## Overview

People write the same number in many ways. ``PhoneNumber`` reads them all as one value.

```swift
import Turkuaz

PhoneNumber("5321234567")?.e164             // "+905321234567"
PhoneNumber("0532 123 45 67")?.e164         // "+905321234567"
PhoneNumber("+90 (532) 123 45 67")?.e164    // "+905321234567"
PhoneNumber("+90 (0532) 123 45 67")?.e164   // "+905321234567"
PhoneNumber("(+90 532) 123 45 67")?.e164    // "+905321234567"

let phone = PhoneNumber("5321234567")
phone?.formatted                            // "0532 123 45 67"
phone?.internationalFormatted               // "+90 532 123 45 67"
phone?.kind                                 // .mobile
phone?.masked                               // "0532 *** ** 67"
```

Use `formatted` on screen and `e164` for `tel:` links. A leading 0 after the country code, and a plus inside the parentheses, need version 0.8.0 or later.

### Printing hides a part

Printing the value shows `masked`, so a whole number doesn't end up in your logs by accident. That also goes for text such as `"\(phone)"`, so write `formatted` when people should see the number:

```swift
import SwiftUI
import Turkuaz

let number = PhoneNumber("5321234567")!
print(number)              // 0532 *** ** 67
Text("\(number)")          // shows 0532 *** ** 67
Text(number.formatted)     // shows 0532 123 45 67
```

`rawValue`, encoding, `dump` and `Mirror` always give the whole number. Before version 0.8.0, printing did too. [Moving to a newer version](https://github.com/HaydarTaha/Turkuaz/blob/main/Docs/MIGRATION.md) shows what to change.

### Send it to a server

Encoding a ``PhoneNumber`` writes `rawValue`, the 10 digits without the country code. It does that for every number, also for one that was read with `+90`:

```swift
import Foundation
import Turkuaz

let number = PhoneNumber("+905321234567")!
String(decoding: try JSONEncoder().encode([number]), as: UTF8.self)    // ["5321234567"]
number.e164                                                            // "+905321234567"
```

Most servers expect `e164`, so send that unless yours asks for the 10 digits. ``PhoneNumber`` reads both.

### Mobile or landline

```swift
PhoneNumber("0532 123 45 67")?.kind    // .mobile
PhoneNumber("0216 345 67 89")?.kind    // .landline
PhoneNumber("0850 123 45 67")?.kind    // .nonGeographic
PhoneNumber("0570 123 45 67")?.kind    // .nonGeographic
```

A few codes that start with 5 don't belong to a person's phone: 512 is for paging, 570 to 575 are for lines between machines, 592 is for satellite phones, and 594 is for railways.

### When you get nil

- The country code isn't +90.
- There aren't 10 digits after the country code or the leading 0.
- The area code doesn't exist, as in `0213 345 67 89`.
- It starts with 8 or 9, and the code isn't 800, 811, 822, 850, 888, 898 or 900.
- It's a seven digit 444 number or a short number such as 112. Those aren't covered.

### What it can't tell you

A valid number is well formed. It doesn't mean that the line is in use. Any number starting with 5 is accepted, because new mobile ranges keep opening. If the regulator opens a new code that starts with 8 or 9, it needs a new version of Turkuaz. For numbers from other countries, use a library that covers them.

The area codes come from the regulator's [list](https://www.btk.gov.tr/cografi-numaralar), and the ranges from its [general numbering plan](https://www.btk.gov.tr/genel-numaralandirma-plani).
