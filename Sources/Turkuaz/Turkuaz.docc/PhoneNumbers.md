# Checking Turkish phone numbers

Read a phone number from Türkiye however it was typed, and format it in Swift.

## Overview

People write the same number in many ways. ``PhoneNumber`` reads them all as one value.

```swift
import Turkuaz

PhoneNumber("5321234567")?.e164             // "+905321234567"
PhoneNumber("0532 123 45 67")?.e164         // "+905321234567"
PhoneNumber("+90 (532) 123 45 67")?.e164    // "+905321234567"

let phone = PhoneNumber("5321234567")
phone?.formatted                            // "0532 123 45 67"
phone?.internationalFormatted               // "+90 532 123 45 67"
phone?.kind                                 // .mobile
phone?.masked                               // "0532 *** ** 67"
```

Use `e164` for servers and `tel:` links, and `formatted` on screen. Printing the value shows the whole number, so use `masked` in logs. It needs version 0.3.0 or later.

### Mobile or landline

```swift
PhoneNumber("0532 123 45 67")?.kind    // .mobile
PhoneNumber("0216 345 67 89")?.kind    // .landline
PhoneNumber("0850 123 45 67")?.kind    // .nonGeographic
```

### When you get nil

- The country code isn't +90.
- There aren't 10 digits after the country code or the leading 0.
- The area code doesn't exist, as in `0213 345 67 89`.
- It starts with 8 or 9, and the code isn't 800, 811, 822, 850, 888, 898 or 900.
- It's a seven digit 444 number or a short number such as 112. Those aren't covered.

### What it can't tell you

A valid number is well formed. It doesn't mean that the line is in use. Any number starting with 5 is accepted, because new mobile ranges keep opening. If the regulator opens a new code that starts with 8 or 9, it needs a new version of Turkuaz. For numbers from other countries, use a library that covers them.

The area codes come from the regulator's [list](https://www.btk.gov.tr/cografi-numaralar), and the ranges from its [general numbering plan](https://www.btk.gov.tr/genel-numaralandirma-plani).
