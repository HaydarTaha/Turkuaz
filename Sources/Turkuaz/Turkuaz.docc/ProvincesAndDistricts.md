# Choosing a province and a district

Fill an il and ilçe picker in Swift without a server, and store what was chosen.

## Overview

``Province`` has the 81 provinces of Türkiye, and ``District`` has their 973 districts. Both lists are inside the package.

```swift
import Turkuaz

let istanbul = Province(plateCode: 34)!
District.all(in: istanbul).count                // 39

let district = District(name: "kadikoy", in: istanbul)
district?.name                                  // "Kadıköy"
district?.province.name                         // "İstanbul"
district?.description                           // "Kadıköy/İstanbul"

District(name: "Çankaya", in: istanbul)         // nil, Çankaya is in Ankara
```

`District` needs Turkuaz 0.4.0 or later. If you only need the names, `districts` on a province gives them as strings.

### Two pickers in SwiftUI

```swift
import SwiftUI
import Turkuaz

struct PlacePicker: View {
    @State private var province = Province.all[33]
    @State private var district: District?

    var body: some View {
        Picker("İl", selection: $province) {
            ForEach(Province.all, id: \.self) { Text($0.name) }
        }
        .onChange(of: province) { _ in district = nil }
        Picker("İlçe", selection: $district) {
            Text("Seçin").tag(District?.none)
            ForEach(District.all(in: province), id: \.self) { Text($0.name).tag(District?.some($0)) }
        }
    }
}
```

``Province/all`` is in the order of the plate codes. To list them by name, use `Province.all.sorted { $0.name.turkishPrecedes($1.name) }`, from Turkuaz 0.9.0. The districts of a province are already in order.

### The same name in two provinces

Some names are in more than one province, so a name alone isn't enough.

```swift
District.all(named: "Ereğli").map(\.description)    // ["Ereğli/Konya", "Ereğli/Zonguldak"]
```

In the 51 provinces without a metropolitan municipality, the central district is called `Merkez`.

### What is stored

A province is stored as its plate code, and a district as its province and name:

```json
{"province": 34, "name": "Kadıköy"}
```

There is no official number for a district in the source that Turkuaz uses, so it doesn't make one up. That means the name matters when it changes:

- **A new name:** the version that brings it will still read the old name, and give you the district with its new name.
- **A district that moves to another province or is closed:** a stored copy no longer decodes. The [changelog](https://github.com/HaydarTaha/Turkuaz/blob/main/CHANGELOG.md) will say so.

Names that changed before 0.4.0, such as `Eyüp`, aren't read.

### What it can't tell you

The list is from 17 June 2026, and a later change needs a new version of Turkuaz. Neighbourhoods aren't covered. For a whole address, see <doc:Addresses>. [Data sources](https://github.com/HaydarTaha/Turkuaz/blob/main/Docs/DATA_SOURCES.md#districts) explains where the names come from.
