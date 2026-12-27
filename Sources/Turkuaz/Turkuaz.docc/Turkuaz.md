# ``Turkuaz``

Checks and formats the things people type into Turkish apps.

## Overview

Each type can only be created from a valid value, so once you have one you don't need to check it again.

```swift
TCKN("10000000146")                       // valid
TCKN("10000000147")                       // nil, the last digit is wrong
LicensePlate("34abc123")?.province        // "İstanbul"
PhoneNumber("+90 (532) 123 45 67")?.e164  // "+905321234567"
Province(plateCode: 34)?.districts        // the 39 districts of İstanbul
```

A valid value is well formed. It doesn't mean that the person, company, account or vehicle exists.

## Topics

### Identity

- ``TCKN``
- ``VKN``

### Contact and payment

- ``PhoneNumber``
- ``TurkishIBAN``

### Places

- ``Province``

### Vehicles

- ``LicensePlate``
