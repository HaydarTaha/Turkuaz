# Writing an address

Keep the parts of a Turkish address apart, and write them the way the post asks in Swift.

## Overview

``TurkishAddress`` starts from a ``District``, so the ilçe always belongs to its il. Everything else is optional. It needs Turkuaz 0.4.0 or later.

```swift
import Turkuaz

let kadikoy = District(name: "Kadıköy", in: Province(plateCode: 34)!)!
let address = TurkishAddress(
    district: kadikoy,
    neighborhood: "Örnek Mah.",
    street: "Deneme Cad.",
    number: "28/A",
    unit: "5",
    postalCode: PostalCode("34000")
)

address.formatted
// Örnek Mah.
// Deneme Cad. No: 28/A Daire: 5
// 34000 Kadıköy/İstanbul

address.singleLineFormatted
// Örnek Mah. Deneme Cad. No: 28/A Daire: 5 34000 Kadıköy/İstanbul
```

Parts are kept as they were typed, so include words such as `Mah.` and `Cad.` yourself. `No:` and `Daire:` are added for you. The post has rules for the order and the lines, but we found none for these two labels. Line breaks and repeated spaces become one space.

The name of the person or company isn't part of the address. Write it on the lines above.

### Postal codes

A ``PostalCode`` has five digits and starts with the plate code of a province.

```swift
PostalCode("01010")?.province.name    // "Adana"
PostalCode("1010")                    // nil, the zero is missing
PostalCode("82000")                   // nil, there is no province 82
```

It's stored as text, because a number would lose the zero at the start. An address doesn't compare its postal code with the district. To warn about a likely mistake, compare the provinces:

```swift
func warning(for address: TurkishAddress) -> String? {
    guard let code = address.postalCode, code.province != address.province else { return nil }
    return "Posta kodu bu ile ait görünmüyor"
}
```

### Personal data

Printing an address shows only the district and province, such as `Kadıköy/İstanbul`, so a whole address doesn't end up in your logs by accident. `formatted`, encoding, `dump` and `Mirror` give all of it.

### What it can't tell you

Turkuaz can't tell whether a street, a building or a postal code exists, or whether the post delivers there. It doesn't read an address out of free text.

It also has no list of postal codes or neighbourhoods. The post doesn't allow copying its list without permission. [Data sources](https://github.com/HaydarTaha/Turkuaz/blob/main/Docs/DATA_SOURCES.md) has the details.
