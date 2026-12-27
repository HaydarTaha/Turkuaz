# Moving to a newer version

- **To 1.0.0, from any older version:** change the line to `from: "1.0.0"` yourself. `from: "0.9.1"` never installs it, and neither does `exact:` with a candidate. If a library in your project uses Turkuaz, that library has to change its line first.
- **From 0.9.1 or 1.0.0-rc.4 to 1.0.0:** the code is the same, so nothing else changes.
- **From 0.9.0 to 0.9.1:** nothing to change in your code, unless you followed one of the two guides that the [changelog](../CHANGELOG.md#091---2026-12-28) corrects. `turkishPrecedes(_:)` puts some rare spaces, punctuation and currency signs in another place, so sort a saved list again if it has them.
- **From 0.8.1 to 0.9.0:** nothing to change. There are two new functions.
- **From 1.0.0-rc.3 or 1.0.0-rc.2:** they have the code of 0.9.0 and 0.8.1, so read the lines above from there. With `from:` and the number of a candidate, the next package update installs 1.0.0 by itself. Change the line anyway, because it also allows later trial versions.
- **From 0.8.0 to 0.8.1:** nothing to change. An amount multiplied by a rate with many digits can differ by one kuruş, because the old result was wrong. The [changelog](../CHANGELOG.md) has an example.
- **To 0.8.0 or later, from 0.7.0 or older:** a printed phone number or tax number now has stars in it. **The compiler doesn't tell you.** Read the next part before you update.
- **From 1.0.0-rc.1:** it has the code of 0.7.0, so the next part is for you too.
- **From 0.6.1 or older:** `province` of a licence plate has another type as well.
- **From 0.2.1 or older:** some saved values no longer open, and decoding errors have another text. Read the rest too.

## From 0.7.0 or older to 0.8.0

Printing a `PhoneNumber` or a `VKN` shows `masked`, as `TCKN` and `TurkishIBAN` always did. This is so that they don't end up in logs. It also changes every text that you build from the value:

| Old | Before | Now | Write this |
| --- | --- | --- | --- |
| `"\(phone)"`, `Text("\(phone)")` | `0532 123 45 67` | `0532 *** ** 67` | `phone.formatted`, `Text(phone.formatted)` |
| `"\(vkn)"`, `Text("\(vkn)")` | `1234567890` | `123*******` | `vkn.rawValue`, `Text(vkn.rawValue)` |
| `phone.description`, `String(describing: phone)` | `0532 123 45 67` | `0532 *** ** 67` | `phone.formatted` |
| `vkn.description`, `String(describing: vkn)` | `1234567890` | `123*******` | `vkn.rawValue` |

`rawValue`, `formatted`, `internationalFormatted`, `e164`, `masked`, comparing and encoding didn't change. Saved values open as before. A `LicensePlate` is still printed in full.

### Worse than a wrong label

Look for these first. They don't crash and give no error, but the number is lost or mixed up:

| The printed value is used in | What happens now | Write this |
| --- | --- | --- |
| A link: `URL(string: "tel:\(phone)")` | The link has stars in it instead of the number | `phone.e164` |
| A request to a server, or a query such as `?vkn=\(vkn)` | The server gets `123*******` | `vkn.rawValue`, `phone.e164` |
| A file, a database or `UserDefaults` | The stars are saved, and the number can't be brought back | `rawValue`, or encode the value itself |
| A dictionary key, a file name or an `id` | Different numbers get the same key, so one overwrites the other. Tax numbers with the same first three digits all become the same. Keys that were saved before are no longer found. | `rawValue`, or the value itself as the key |
| A comparison: `"\(vkn)" == text` | It's never true for a whole number | `VKN(text) == vkn` |

### Find them before you update

What you should write instead already works in 0.3.0 and later, so you can change your code first and update after that.

1. Add this to your app for a moment and build it. It works with the old version too, and gives a warning at each `"\(phone)"` and `"\(vkn)"` that makes a `String`. Add it to each of your modules that uses Turkuaz, and delete it when you are done.

```swift
extension DefaultStringInterpolation {
    @available(*, deprecated, message: "Has stars in it since Turkuaz 0.8.0")
    mutating func appendInterpolation(_ value: PhoneNumber) { appendInterpolation(value.masked) }

    @available(*, deprecated, message: "Has stars in it since Turkuaz 0.8.0")
    mutating func appendInterpolation(_ value: VKN) { appendInterpolation(value.masked) }
}
```

2. That doesn't find everything. Search your project for `.description`, `String(describing:`, `String(reflecting:` and `Text("\(`, and for optional values and arrays inside `"\( )"`.
3. Then look at the places where a number leaves your app: links, requests, files and keys.

**You can get 0.8.0 without asking for it.** `from: "0.7.0"` allows every version below 1.0.0, so the next package update installs it. To wait, write `.upToNextMinor(from: "0.7.0")` instead.

### Smaller changes

- `kind` of a phone number that starts with 570 to 575 is `nonGeographic`. If you only accept `mobile`, these are now refused. They belong to machines.
- An empty licence plate throws `invalidLength` instead of `invalidFormat`.
- Some text that was refused is now accepted: line breaks around a value, `+90 (0312) 345 67 89` and `(+90 312) 345 67 89`.

## From 0.6.1 or older to 0.7.0

`LicensePlate.province` was the name of the province, and is now a `Province`, as in `PostalCode`, `District` and `TurkishAddress`. Saved plates aren't affected, and are still stored as one string such as `34ABC123`.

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
.package(url: "https://github.com/HaydarTaha/Turkuaz", from: "1.0.0")
```

Swift Package Manager reads `from: "0.2.1"` as "0.2.1 or later, but below 1.0.0". So you may already have a newer version than you wrote, but never 1.0.0. `Package.resolved` shows which one.

Before 1.0.0, a minor version such as 0.7.0 could break your code. From 1.0.0 on, something public is only removed or changed in a new major version. [Versions and promises](VERSIONING.md) has the rules.

## Saved values that no longer open

Older versions accepted a few values that can't be real. If your app saved one of them, decoding it now throws a `DecodingError`, and `init(rawValue:)` returns `nil`.

| Saved with | Type | What is refused now | Example | Reason you get | Since |
| --- | --- | --- | --- | --- | --- |
| 0.1.0, 0.1.1 | `TurkishIBAN` | The tenth character isn't 0. The central bank reserves it and always sets it to 0. | `TR021880771992146640848368` | `invalidFormat` | 0.1.2 |
| 0.1.0 to 0.2.0 | `TurkishIBAN` | The check digits are 00, 01 or 99, which are never given out. | `TR005998909524928780307801` | `invalidChecksum` | 0.2.1 |
| 0.1.0 to 0.2.0 | `PhoneNumber` | It starts with 8 or 9, but the code isn't 800, 811, 822, 850, 888, 898 or 900. | `9999694043` | `unknownCode` | 0.2.1 |
| 0.1.0 to 0.2.1 | `LicensePlate` | A letter or digit has an extra accent mark on it. | `21LR13̧1` | `invalidCharacters` | 0.3.0 |

Everything else still opens and is written back the same way. Nothing saved by 0.3.0 or later is refused.

**How we know:** on 27 and 28 December 2026 we gave the same 24,306 made up inputs, valid and invalid, to each of the released versions up to 0.9.1, without the candidates, and let each one save what it accepted. Then we opened all of it with the code of 1.0.0. Only the four kinds in the table failed. `MigrationTests.swift` keeps an example of each.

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

Before 0.3.0, the text of a `DecodingError` had the whole value in it, for example an identity number. If you search for that text, use `underlyingError` instead: it's a `ValidationError` if the value breaks a rule. [Telling people what is wrong](../Sources/Turkuaz/Turkuaz.docc/ValidationErrors.md#decode-json) lists the errors that don't have one.

In 0.5.0 and 0.6.0 there was one exception. A `TurkishMoney` or `Province` that came as a number that isn't whole, or is too large, still had that number in the error. In that case there is no `underlyingError`, because the number couldn't be read at all. The same is true for `Province` in 0.2.0 to 0.4.0.

## What is new

The [changelog](../CHANGELOG.md) has everything. The parts that replace code you may have written yourself:

| You have | You can use | From |
| --- | --- | --- |
| Your own guess about why a value is wrong | `init(validating:)` | 0.3.0 |
| Your own masking of tax and phone numbers | `masked`, which is also what printing shows since 0.8.0 | 0.3.0 |
| A province and a district name kept apart | `District` | 0.4.0 |
| An amount in a `Double` | `TurkishMoney` | 0.5.0 |
| A list of holidays | `TurkishCalendar` | 0.6.0 |
| Your own sorting of Turkish names | `turkishPrecedes` | 0.9.0 |
| A price divided by 1.2 with `Decimal` | `divided(by:rounding:)` | 0.9.0 |
