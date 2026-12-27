# Moving from 0.2.1 or older

Code written for 0.1.0 to 0.6.0 compiles with 0.6.1 without changes. Two things can behave differently: some saved values no longer open, and decoding errors have another text.

## Change the version

```swift
.package(url: "https://github.com/HaydarTaha/Turkuaz", from: "0.6.1")
```

While the version starts with 0, Swift Package Manager treats `from: "0.2.1"` as "0.2.1 or later, but below 1.0.0". You may already have a newer version without having changed anything. `Package.resolved` shows which one.

## Saved values that no longer open

Older versions accepted a few values that can't be real. If your app saved one of them, decoding it now throws a `DecodingError`, and `init(rawValue:)` returns `nil`.

| Saved with | Type | What is refused now | Example | Reason you get | Since |
| --- | --- | --- | --- | --- | --- |
| 0.1.0, 0.1.1 | `TurkishIBAN` | The tenth character isn't 0. The central bank reserves it and always sets it to 0. | `TR021880771992146640848368` | `invalidFormat` | 0.1.2 |
| 0.1.0 to 0.2.0 | `TurkishIBAN` | The check digits are 00, 01 or 99, which are never given out. | `TR005998909524928780307801` | `invalidChecksum` | 0.2.1 |
| 0.1.0 to 0.2.0 | `PhoneNumber` | It starts with 8 or 9, but the code isn't 800, 811, 822, 850, 888, 898 or 900. | `9999694043` | `unknownCode` | 0.2.1 |
| 0.1.0 to 0.2.1 | `LicensePlate` | A letter or digit has an extra accent mark on it. | `21LR13̧1` | `invalidCharacters` | 0.3.0 |

Everything else still opens and is written back the same way. Nothing saved by 0.3.0 or later is refused.

**How we know:** on 27 December 2026 we gave the same 24,306 made up inputs, valid and invalid, to each of the nine released versions, and let each one save what it accepted. Then we opened all of it with the code of 0.6.1. Only the four kinds in the table failed. `MigrationTests.swift` keeps an example of each.

## What to do with them

Don't correct such a value in code, and don't delete it without telling the person. Keep the text, show it, and ask for it again.

One bad value makes the whole decoding fail, so a single plate can hide a whole list. If your app has data from before 0.3.0, read it with a type like this one first:

```swift
enum Saved<Value: RawRepresentable>: Decodable where Value.RawValue == String {
    case valid(Value)
    case invalid(String)

    init(from decoder: any Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        self = Value(rawValue: text).map(Saved.valid) ?? .invalid(text)
    }
}

let plates = try JSONDecoder().decode([Saved<LicensePlate>].self, from: json)
```

The text in `invalid` can be personal data, so keep it out of your logs.

## Decoding errors

Before 0.3.0, the text of a `DecodingError` had the whole value in it, for example an identity number. If you search for that text, use `underlyingError` instead: it's a `ValidationError`.

In 0.5.0 and 0.6.0 there was one exception. A `TurkishMoney` or `Province` that came as a number that isn't whole, or is too large, still had that number in the error. In that case there is no `underlyingError`, because the number couldn't be read at all. The same is true for `Province` in 0.2.0 to 0.4.0.

## What is new

The [changelog](../CHANGELOG.md) has everything. The parts that replace code you may have written yourself:

| You have | You can use | From |
| --- | --- | --- |
| Your own guess about why a value is wrong | `init(validating:)` | 0.3.0 |
| Your own masking of tax and phone numbers | `masked` | 0.3.0 |
| A province and a district name kept apart | `District` | 0.4.0 |
| An amount in a `Double` | `TurkishMoney` | 0.5.0 |
| A list of holidays | `TurkishCalendar` | 0.6.0 |
