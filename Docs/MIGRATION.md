# Moving to a newer version

- **To 0.7.0, from any older version:** `province` of a licence plate has another type. Read the next part.
- **From 0.7.0 to 1.0.0-rc.1:** the code is the same, so nothing changes. [Release candidates](VERSIONING.md#release-candidates) shows how to install it.
- **From 0.2.1 or older:** some saved values no longer open, and decoding errors have another text. Read the rest too.

## From 0.6.1 or older to 0.7.0

`LicensePlate.province` was the name of the province, and is now a `Province`, as in `PostalCode`, `District` and `TurkishAddress`. It's the only change that can break your code. Saved plates aren't affected, and are still stored as one string such as `34ABC123`.

| Old | New |
| --- | --- |
| `plate.province` | `plate.province.name` |
| `plate.province == "İstanbul"` | `plate.province.plateCode == 34` or `plate.province.name == "İstanbul"` |
| `Province(plateCode: plate.provinceCode)` | `plate.province`, but the old code still works |
| `LicensePlate.provinces` | `Province.all.map(\.name)`. The old code still works, with a warning. |

Most old code no longer compiles, so the compiler shows you where to add `.name`:

```text
let name: String = plate.province
error: cannot convert value of type 'Province' to specified type 'String'

Text(plate.province)
error: initializer 'init(_:)' requires that 'Province' conform to 'StringProtocol'

plate.province == "İstanbul"
error: referencing operator function '==' on 'StringProtocol' requires that 'Province' conform to 'StringProtocol'
```

### Code that still compiles

The compiler can't help where any type is allowed. **Search your project for `.province` before you update**, and look for these:

| Old code | Before | Now |
| --- | --- | --- |
| `"\(plate.province)"`, `print(plate.province)` | `İstanbul` | The same |
| `try JSONEncoder().encode(["province": plate.province])` | `{"province":"İstanbul"}` | `{"province":34}` |
| `let values: [String: Any] = ["province": plate.province]`, then `values["province"] as? String` | `İstanbul` | `nil` |
| The same `values` with `JSONSerialization` | Works | Crashes, because a `Province` isn't a JSON object |
| `UserDefaults.standard.set(plate.province, forKey: "province")` | Works | Crashes, because a `Province` isn't a property list value |

Code that sends events to an analytics service often looks like the last three. Write `plate.province.name` in all of them.

**You can get 0.7.0 without asking for it.** `from: "0.6.1"` allows every version below 1.0.0, so the next package update installs it. To wait, write `.upToNextMinor(from: "0.6.1")` instead.

## Change the version

```swift
.package(url: "https://github.com/HaydarTaha/Turkuaz", from: "0.7.0")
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

**How we know:** on 27 December 2026 we gave the same 24,306 made up inputs, valid and invalid, to each of the ten released versions, up to 0.6.1, and let each one save what it accepted. Then we opened all of it with the code of 0.7.0. Only the four kinds in the table failed. `MigrationTests.swift` keeps an example of each.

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
