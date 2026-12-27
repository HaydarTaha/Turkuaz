# Checking Turkish IBANs

Validate and format an IBAN from Türkiye in Swift.

## Overview

A Turkish IBAN has 26 characters: `TR`, two check digits, a five digit bank code, a zero, and a 16 character account number. ``TurkishIBAN`` checks that layout as well as the ISO 13616 check digits.

```swift
import Turkuaz

let iban = TurkishIBAN("tr33 0006 1005 1978 6457 8413 26")
iban?.rawValue         // "TR330006100519786457841326"
iban?.formatted        // "TR33 0006 1005 1978 6457 8413 26"
iban?.bankCode         // "00061"
iban?.accountNumber    // "0519786457841326"
iban?.masked           // "TR33 **** 1326"

TurkishIBAN("TR340006100519786457841326")    // nil, the check digits are wrong
```

Use `rawValue` for storage and servers, and `formatted` on screen. Printing the value shows `masked`, so a whole IBAN doesn't end up in your logs by accident. `dump` and `Mirror` still show all of it.

### When you get nil

- It starts with another country code, or with none. Only `TR` is accepted.
- It isn't 26 characters long.
- It has hyphens. Only spaces are ignored.
- There is a letter in the bank code, or the digit after it isn't zero.
- The check digits don't match, or they are 00, 01 or 99. Those are never given out.

### What it can't tell you

A valid IBAN is well formed. It doesn't mean that the account exists, or whose it is. Turkuaz gives the bank's code, but not its name or its SWIFT (BIC) code.

The rules come from the central bank's [communiqué 2008/6](https://www.resmigazete.gov.tr/eskiler/2008/10/20081010-8.htm) and its [2021 amendment](https://www.resmigazete.gov.tr/eskiler/2021/08/20210805-17.htm).
