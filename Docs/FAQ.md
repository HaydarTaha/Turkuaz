# Questions

### Does a valid number mean that the person or account exists?

No. It only means that the number is well formed. Turkuaz never asks a server, so don't use it to prove who someone is.

### Why is 11111111111 refused?

It's a placeholder for invoices, not an identity number. The same goes for `2222222222`. Allow them yourself, before you create a `TCKN` or a `VKN`.

### A real number is refused. What now?

Please [open an issue](https://github.com/HaydarTaha/Turkuaz/issues/new/choose), but never post the real number. Describe it, for example "a landline with area code 212", or make up one with the same problem. `init(validating:)` tells you the reason, which helps us.

### Which bank does an IBAN belong to?

`bankCode` gives the code, but not the name. We haven't found a list of names that we may copy.

### Why are there no neighbourhoods, or a full list of postal codes?

The post doesn't allow copying its lists without permission. [Data sources](DATA_SOURCES.md) has the details.

### Why is there no MERSİS number or region?

How a MERSİS number is made isn't public, so Turkuaz could only count its digits. For the seven geographic regions, we found no official list of which province belongs where. [Data sources](DATA_SOURCES.md#looked-at-but-not-used) has the details.

### What happens in 2028?

`TurkishCalendar` throws `UnknownYear` until a new version has the dates. They are usually published in the summer of the year before. An app without that version can get the error earlier, when it counts from December 2027 into January. [Versions and promises](VERSIONING.md#holidays) has more.

### Can the app work out the religious holidays itself?

Turkuaz doesn't, because a calculated date can be a day off. You can't add a year yourself either: `extraDaysOff` is for your own days off, and only works inside the covered years.

### Is it safe to store these values?

They are stored as plain text or numbers, without encryption. An identity number is personal data, so where you keep it and for how long is up to your app. Printing an identity number, tax number, IBAN or phone number shows only a part of it, and printing an address only its district and province. Encoding, `dump` and `Mirror` give all of it. A licence plate is printed in full.

### Why does my app show stars instead of a phone number?

Since version 0.8.0, `"\(phone)"` gives `0532 *** ** 67`, so that numbers don't end up in logs. Write `phone.formatted` on screen. A tax number needs `vkn.rawValue`. [Moving to a newer version](MIGRATION.md#from-070-or-older-to-080) says where else to look.

### Why does my list put Çorum after Zonguldak?

Swift's plain `sorted()` goes by the number of each character. Write `names.sorted { $0.turkishPrecedes($1) }`, from version 0.9.0. [Turkish text](../Sources/Turkuaz/Turkuaz.docc/TurkishText.md#sort) has the exact order.

### Does it work with UIKit, on a server, or with Objective-C?

It has no user interface, so it works with UIKit and SwiftUI. The tests run on Linux too. There is no support for Objective-C, because its types are Swift structs.

### Does it collect anything?

No. It has no network code, no tracking and no dependencies.

### Which version should I use?

The latest one without a hyphen. Only that one gets fixes. A version such as `1.0.0-rc.3` is for [trying the next one](VERSIONING.md#release-candidates). [Versions and promises](VERSIONING.md) says what can change, and [Moving to a newer version](MIGRATION.md) helps with an old one.

## Get help

- **You tried it and want to say how it went:** use [this form](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml).
- **A question, a bug or an idea:** [open an issue](https://github.com/HaydarTaha/Turkuaz/issues/new/choose), in English or Turkish.
- **A crash, or personal data that shows up where it shouldn't:** use the [private form](../SECURITY.md) instead.

One person looks after Turkuaz in their free time, so an answer can take a while.
