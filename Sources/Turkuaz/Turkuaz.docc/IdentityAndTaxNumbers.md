# Checking identity and tax numbers

Validate a Turkish identity number (TCKN, T.C. kimlik no) or tax number (VKN, vergi kimlik no) in Swift.

## Overview

Both numbers end in check digits, so most typing mistakes can be caught on the device, before anything is sent to a server.

```swift
import Turkuaz

if let id = TCKN("100 000 001 46") {
    id.rawValue          // "10000000146"
    print(id)            // 100********
}

TCKN("10000000147")      // nil, the last digit is wrong
VKN("1234567890")        // valid
VKN("1234567891")        // nil
```

Spaces and hyphens are ignored. Any other character makes the value invalid.

### Check a field in SwiftUI

```swift
import SwiftUI
import Turkuaz

struct IdentityField: View {
    @State private var text = ""

    var body: some View {
        TextField("TC kimlik no", text: $text)
        if !text.isEmpty, TCKN(text) == nil {
            Text("Geçersiz kimlik numarası")
        }
    }
}
```

### Decode JSON

Both types are `Codable` and are stored as plain strings. Decoding throws an error if the number isn't valid.

```swift
struct Customer: Codable {
    var id: TCKN
}
```

### When you get nil

- The length is wrong. A TCKN has 11 digits and a VKN has 10.
- A TCKN starts with 0.
- A check digit doesn't match.
- It's an invoice placeholder such as `11111111111` or `2222222222`. Those aren't valid numbers, so allow them yourself if you need them.

### Personal data

Printing a ``TCKN`` shows only the first three digits. Printing a ``VKN`` shows the whole number, so use `masked` in logs. For a VKN it needs version 0.3.0 or later.

```swift
VKN("1234567890")?.masked    // "123*******"
```

`rawValue`, encoding, `dump` and `Mirror` always give the whole number.

### What it can't tell you

A valid number is well formed. It doesn't mean that the person or company exists, or that the number belongs to whoever typed it.

I haven't found an official text that explains these check digits, so Turkuaz uses the widely known calculations.
