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
| ``LicensePlate`` | `invalidCharacters`, `invalidLength`, `unknownCode`, `invalidFormat` |
| ``Province`` | `unknownCode` |
| ``PostalCode`` | `invalidCharacters`, `invalidLength`, `unknownCode` |
| ``TurkishMoney`` | `invalidCharacters`, `invalidLength`, `invalidFormat` |
| ``TurkishDate`` | `invalidCharacters`, `invalidLength`, `invalidFormat` |

If more than one thing is wrong, you get the first one that Turkuaz finds.

Empty text is `invalidLength` for every type that reads text. For a ``LicensePlate`` that is the only case: one with too few or too many digits is `invalidFormat`. An amount that is too large for ``TurkishMoney`` is `invalidLength` too, because there is no separate reason for it.

Spaces and line breaks around the value are ignored, because copied text often has them. Only ``TurkishDate`` refuses them. Before version 0.8.0, most types refused a line break.

### Decode JSON

A value that breaks a rule throws `DecodingError.dataCorrupted`, and its `underlyingError` is the ``ValidationError``. Other mistakes in the JSON never get as far as the rules, so there is no ``ValidationError`` for them:

| The JSON has | Error | `underlyingError` |
| --- | --- | --- |
| A value from the table above, such as `"10000000147"` for a ``TCKN`` or `82` for a ``Province`` | `dataCorrupted` | The ``ValidationError`` |
| A number that isn't whole or is too large, for a ``TurkishMoney`` or ``Province`` | `dataCorrupted` | None |
| A ``District`` with a name that its province doesn't have | `dataCorrupted` | None |
| Another type, such as text for an amount or a number for a ``PhoneNumber`` | `typeMismatch` | None |
| `null`, or a part that is missing | `valueNotFound` or `keyNotFound` | None |

A ``District`` and a ``TurkishAddress`` are objects. An error in one of their parts is the same as for that part alone, and the `codingPath` names it, for example `postalCode`. In an address, only the district has to be there.

### Personal data

A ``ValidationError`` never contains the value, and neither does the `DecodingError` for it. Before 0.3.0, that `DecodingError` had the whole value in its description, so it could end up in your logs.
