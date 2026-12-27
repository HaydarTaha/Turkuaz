# Working with Turkish text

Change case, sort and search in Turkish correctly in Swift, whatever language the device uses.

## Overview

Turkish has two letters where English has one: ı and I, i and İ. Plain `uppercased()` turns `istanbul` into `ISTANBUL`, which is wrong in Turkish.

```swift
import Turkuaz

"ışık istanbul".turkishUppercased()    // "IŞIK İSTANBUL"
"IŞIK İSTANBUL".turkishLowercased()    // "ışık istanbul"
```

### Sort

Plain `sorted()` puts Çorum, İzmir and Şırnak after Zonguldak. Use ``Swift/String/turkishPrecedes(_:)``, from Turkuaz 0.9.0:

```swift
["Zonguldak", "İzmir", "Iğdır", "Çorum"].sorted { $0.turkishPrecedes($1) }
// ["Çorum", "Iğdır", "İzmir", "Zonguldak"]

Province.all.sorted { $0.name.turkishPrecedes($1.name) }    // Adana, Adıyaman, Afyonkarahisar, …
```

This is the order:

| What | Where |
| --- | --- |
| Spaces, then punctuation and currency signs | First, so `Ali Can` comes before `Alican` |
| Digits 0 to 9 | Before the letters and one by one, so `10` comes before `2` |
| Letters | a b c ç d e f g ğ h ı i j k l m n o ö p q r s ş t u ü v w x y z |
| Emoji, other scripts with their digits, other symbols, and letters such as ß | Last, in the order of Unicode |
| â, î, û and other letters with an accent | With the plain letter. The accent only decides if everything else is the same: `kar`, `kâr`, `karı` |
| Capital letters | Decide last, after the small ones: `kar`, `Kar`, `kâr`, `Kâr` |

For signs, this is what happens exactly:

- All spaces and line breaks have the same place, also wide ones such as U+3000.
- Next come the common signs, in the order of Unicode. These are all characters of ASCII that aren't a letter, digit or space, and everything but the spaces in U+0080–00BF, U+2000–206F and U+20A0–20CF. So `+`, `=`, `°`, `½` and `₺` count as signs here.
- After them comes all other punctuation and every other currency sign, such as `、` and `＄`, also in the order of Unicode.
- Other symbols, such as ≤, → and ™, are last, together with emoji.
- A sign or digit with a mark on it goes with the plain one: ≠ with `=`, and 1️⃣ with `1`.
- Digits of other scripts, such as ٣, are last too.

Up to version 0.9.0, the wide spaces, `、`, `＄` and others outside the common signs came after the letters.

The order is part of Turkuaz, so it's the same on Apple platforms and Linux. Two texts that Swift calls equal have the same place, also when one of them has its accents as separate characters.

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
- Sorting by number, so that `2` comes before `10`, isn't covered.
- Swift has to know a character to sort it well. A new character can have another place on an older system.
- Use these on text you know is Turkish. In English, `i` should become `I`.
