# Working with amounts of money

Read, calculate and write amounts in Turkish lira in Swift, without rounding errors.

## Overview

``TurkishMoney`` counts whole kuruş, so `0,10 + 0,20` is exactly `0,30`. It needs Turkuaz 0.5.0 or later.

```swift
import Turkuaz

let price = TurkishMoney("1.250,50")
price?.kurus                      // 125050
price?.formatted                  // "₺1.250,50"
price?.formatted(.abbreviation)   // "1.250,50 TL"
price?.words()                    // "bin iki yüz elli lira elli kuruş"

TurkishMoney(kurus: 125_050)      // the same amount
TurkishMoney(lira: 1250, kurus: 50)
```

The text is the same on every device and platform, whatever its language is.

### Read what people type

In Turkish, a dot separates groups of three digits and a comma comes before the kuruş. ``TurkishMoney`` follows that and doesn't guess.

```swift
TurkishMoney("1250,5")        // 1.250,50
TurkishMoney("1.250")         // 1.250,00
TurkishMoney("₺1.250,50")     // `₺`, `TL` and `TRY` can be before or after the number

TurkishMoney("1.25")          // nil
TurkishMoney("1,250.50")      // nil
TurkishMoney("1,005")         // nil, more than two decimals
```

More than two decimals is an error and never rounded, also when the extra digits are zeros. To tell people what is wrong, use `init(validating:)`. It throws `invalidFormat` for the three above, `invalidCharacters` for something like `5 USD`, and `invalidLength` for empty text and for amounts that are too large.

A number with a dot and three digits, such as `1.250`, is always read the Turkish way. If your text can come from English forms, ask for the format first.

### Calculate

An amount can be up to about 92 quadrillion lira. A calculation that goes past that returns `nil` instead of crashing, so a strange number from a server can't stop your app.

```swift
func total(price: TurkishMoney, count: Int64, shipping: TurkishMoney) -> TurkishMoney? {
    price.multiplied(by: count)?.adding(shipping)
}

let cart = [TurkishMoney(kurus: 19_990), TurkishMoney(kurus: 5_010)]
TurkishMoney.sum(cart)?.formatted    // "₺250,00"
```

There are no `+` and `*` operators, because in Swift they stop the app when a number is too large.

Multiplying by a rate can give a part of a kuruş. You choose how to round it:

```swift
import Foundation

let rate = Decimal(string: "0.175")!
TurkishMoney(kurus: 9_999).multiplied(by: rate, rounding: .plain)?.formatted    // "₺17,50"
```

`.plain` rounds half a kuruş away from zero, and `.bankers` rounds it to the even kuruş. Turkuaz doesn't know which one your contract or tax rule asks for.

Write rates as text, as above. Swift turns a literal such as `0.175` into a `Double` first, even for a `Decimal`.

The product is exact and is rounded only once. Up to version 0.8.0, `.bankers`, `.up` and `.down` could be one kuruş off when the rate had many digits.

### Take tax out of a price

A price of 120 lira with 20% tax is 100 lira without it, because it was multiplied by 1.2. So divide by 1.2:

```swift
import Foundation

let rate = Decimal(string: "1.2")!
TurkishMoney(kurus: 12_000).divided(by: rate, rounding: .plain)?.formatted    // "₺100,00"
TurkishMoney(kurus: 15).divided(by: rate, rounding: .plain)?.formatted        // "₺0,13"
```

``TurkishMoney/divided(by:rounding:)`` needs Turkuaz 0.9.0 or later. The quotient is exact and is rounded only once. Dividing by zero gives `nil`.

**Don't multiply by `1 / 1.2` instead.** That number never ends, so `Decimal` cuts it off and the factor is a little too small. ₺0,15 without tax is exactly 12,5 kuruş, but this way it's a bit less and becomes ₺0,12. With `.plain`, one in six amounts comes out one kuruş too low.

### Split an amount

Equal parts are rounded, so together they can be a few kuruş more or less than the whole. Three parts of ₺100,00 are ₺33,33 each, and that makes ₺99,99. Divide the whole number of kuruş instead, and give one kuruş of the rest to each of the first parts:

```swift
func split(_ total: TurkishMoney, into count: Int) -> [TurkishMoney] {
    guard count > 0 else { return [] }
    let (part, rest) = total.kurus.quotientAndRemainder(dividingBy: Int64(count))
    return (0..<count).map { TurkishMoney(kurus: $0 < abs(rest) ? part + rest.signum() : part) }
}

split(TurkishMoney(kurus: 10_000), into: 3)    // ₺33,34, ₺33,33 and ₺33,33
split(TurkishMoney(kurus: -1), into: 3)        // -₺0,01, ₺0,00 and ₺0,00
```

The parts always add up to the total, and differ by one kuruş at most. For a count of zero or less there are none.

### Amounts in words

```swift
TurkishMoney(kurus: 65_035).words()                // "altı yüz elli lira otuz beş kuruş"
TurkishMoney(kurus: 65_035).words(joined: true)    // "altıyüzelli lira otuzbeş kuruş"
TurkishMoney(kurus: -50).words()                   // "eksi elli kuruş"
TurkishMoney.zero.words()                          // "sıfır lira"
```

The language institute asks for joined numbers on cheques and other commercial papers. That is a spelling rule. Turkuaz can't promise that a document is valid, so check what yours needs.

### What is stored

An amount is stored as its whole number of kuruş: 1.250,50 lira is `125050`.

**Don't decode a ``TurkishMoney`` from a server that sends lira.** A whole number is always read as kuruş, so the amount becomes 100 times too small. You only get an error when there are kuruş after the dot:

```swift
import Foundation

func amounts(in json: String) throws -> [TurkishMoney] {
    try JSONDecoder().decode([TurkishMoney].self, from: Data(json.utf8))
}

try amounts(in: "[1250.00]")    // ₺12,50, not ₺1.250,00
try amounts(in: "[1250.50]")    // throws
```

Convert the lira yourself instead:

```swift
import Foundation

TurkishMoney(decimalValue: Decimal(string: "1250.50")!)?.kurus    // 125050
```

JavaScript reads whole numbers exactly only up to 9007199254740991, which is about 90 trillion lira.

### What it doesn't do

It has no exchange rates, tax rates or interest, and no other currencies. Which rate is right, and how to round it, is up to you.
