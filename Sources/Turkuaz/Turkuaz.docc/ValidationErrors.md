# Telling people what is wrong

Find out why a Turkish identity number, IBAN, phone number or licence plate isn't valid, and show a useful message.

## Overview

`TCKN("…")` returns `nil` for every invalid value. When you want to know the reason, use `init(validating:)`. It accepts exactly the same values, but throws a ``ValidationError`` for the others. It needs Turkuaz 0.3.0 or later.

```swift
import Turkuaz

func problem(with text: String) -> String? {
    do {
        _ = try TCKN(validating: text)
        return nil
    } catch {
        switch error {
        case .invalidLength: return "Kimlik numarası 11 haneli olmalı"
        case .invalidChecksum: return "Numarayı kontrol edin, bir hane yanlış olabilir"
        default: return "Geçersiz kimlik numarası"
        }
    }
}
```

The compiler knows that the error is a ``ValidationError``, so there is nothing to cast. Keep a `default` case for now, because a version before 1.0 may add more reasons. From 1.0 on, only a new major version can.

Turkuaz has no messages of its own. The right words depend on your app and its language.

### What each type throws

| Type | Reasons |
| --- | --- |
| ``TCKN`` | `invalidCharacters`, `invalidLength`, `invalidPrefix`, `invalidChecksum` |
| ``VKN`` | `invalidCharacters`, `invalidLength`, `invalidChecksum` |
| ``TurkishIBAN`` | `invalidCharacters`, `invalidLength`, `invalidPrefix`, `invalidFormat`, `invalidChecksum` |
| ``PhoneNumber`` | `invalidCharacters`, `invalidLength`, `invalidPrefix`, `unknownCode`, `invalidFormat` |
| ``LicensePlate`` | `invalidCharacters`, `unknownCode`, `invalidFormat` |
| ``Province`` | `unknownCode` |
| ``PostalCode`` | `invalidCharacters`, `invalidLength`, `unknownCode` |
| ``TurkishMoney`` | `invalidCharacters`, `invalidLength`, `invalidFormat` |
| ``TurkishDate`` | `invalidCharacters`, `invalidLength`, `invalidFormat` |

If more than one thing is wrong, you get the first one that Turkuaz finds.

### Decode JSON

Decoding an invalid value throws a `DecodingError`, and its `underlyingError` is the ``ValidationError``.

### Personal data

A ``ValidationError`` never contains the value, and neither does the `DecodingError` for it. Before 0.3.0, that `DecodingError` had the whole value in its description, so it could end up in your logs.
