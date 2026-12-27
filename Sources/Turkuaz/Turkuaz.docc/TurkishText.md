# Working with Turkish text

Change case and search in Turkish correctly in Swift, whatever language the device uses.

## Overview

Turkish has two letters where English has one: ı and I, i and İ. Plain `uppercased()` turns `istanbul` into `ISTANBUL`, which is wrong in Turkish.

```swift
import Turkuaz

"ışık istanbul".turkishUppercased()    // "IŞIK İSTANBUL"
"IŞIK İSTANBUL".turkishLowercased()    // "ışık istanbul"
```

### Search

People often type without Turkish letters. `turkishSearchKey()` turns both sides into the same plain form, so `SANLI` finds `Şanlıurfa`.

```swift
let cities = ["İstanbul", "Iğdır", "Şanlıurfa"]
let query = "SANLI".turkishSearchKey()
cities.filter { $0.turkishSearchKey().contains(query) }    // ["Şanlıurfa"]
```

### Limits

- The search key is only for matching, so don't show it. It drops the difference between letters like ş and s.
- Different words can get the same key: `kız` and `kiz` both become `kiz`.
- Use these on text you know is Turkish. In English, `i` should become `I`.
