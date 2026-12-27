# Building a form

Put an identity number, phone number, IBAN, province and district into one SwiftUI form that explains its mistakes.

## Overview

Keep what the person types as text, and create the Turkuaz values from it. When all of them exist, the form is valid and nothing has to be checked again.

```swift
import SwiftUI
import Turkuaz

struct Application {
    let identity: TCKN
    let phone: PhoneNumber
    let iban: TurkishIBAN
    let district: District

    init?(identity: String, phone: String, iban: String, district: District?) {
        guard let identity = TCKN(identity), let phone = PhoneNumber(phone), phone.kind == .mobile,
              let iban = TurkishIBAN(iban), let district
        else { return nil }
        self.identity = identity
        self.phone = phone
        self.iban = iban
        self.district = district
    }
}
```

The example app has the whole form, in `Example/Sources/ApplicationForm.swift`.

### Show a mistake at the right time

A number is always invalid while someone is still typing it. Wait until they leave the field.

```swift
import SwiftUI
import Turkuaz

struct IBANField: View {
    @Binding var text: String
    @State private var problem: String?
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading) {
            TextField("IBAN", text: $text)
                .focused($isFocused)
                .onChange(of: isFocused) { check() }
            if let problem, !isFocused {
                Text(problem).foregroundStyle(.red)
            }
        }
    }

    private func check() {
        do {
            text = try TurkishIBAN(validating: text).formatted
            problem = nil
        } catch {
            switch error {
            case .invalidLength: problem = "IBAN 26 karakter olmalı"
            case .invalidPrefix: problem = "Türk IBAN'ı TR ile başlar"
            default: problem = "IBAN'ı kontrol edin"
            }
        }
    }
}
```

This also writes a valid IBAN in groups of four. An invalid one stays as it was typed, so that the person can correct it. `onChange` without a value needs iOS 17.

### Choose a province, then a district

```swift
import SwiftUI
import Turkuaz

struct PlacePicker: View {
    @Binding var district: District?
    @State private var province: Province?

    var body: some View {
        Picker("İl", selection: $province) {
            Text("Seçin").tag(Province?.none)
            ForEach(Province.all, id: \.self) { Text($0.name).tag(Province?.some($0)) }
        }
        .onChange(of: province) { district = nil }
        if let province {
            Picker("İlçe", selection: $district) {
                Text("Seçin").tag(District?.none)
                ForEach(District.all(in: province), id: \.self) { Text($0.name).tag(District?.some($0)) }
            }
        }
    }
}
```

Clear the district when the province changes. A ``District`` knows its province, so you only have to keep the district.

### Before you send it

- Encoding a value writes its `rawValue`, which is right for a server in most cases. `formatted` is only for people.
- A phone number is the exception. Its `rawValue` has no country code: `5321234567`, also when the person typed `+905321234567`. Most servers expect `e164`, so send that unless yours asks for the 10 digits. <doc:PhoneNumbers> has an example.
- Check everything again on your server. A request doesn't have to come from your app.
- Show `masked` on a summary screen, and keep the whole numbers out of your logs.
