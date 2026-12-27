# ``Turkuaz``

Checks and formats Turkish identity numbers, tax numbers, IBANs, phone numbers, licence plates, addresses and amounts of money. Knows Turkey's public holidays.

## Overview

A number, code or plate can only be created from a valid value, so once you have a ``TCKN`` you don't need to check it again. A ``TurkishAddress`` is different: its district exists, but the street isn't checked, and the postal code isn't compared with the district.

```swift
TCKN("10000000146")                       // valid
TCKN("10000000147")                       // nil, the last digit is wrong
LicensePlate("34abc123")?.province.name   // "İstanbul"
PhoneNumber("+90 (532) 123 45 67")?.e164  // "+905321234567"
Province(plateCode: 34)?.districts        // the 39 districts of İstanbul
```

A valid value is well formed. It doesn't mean that the person, company, account or vehicle exists.

## Topics

### Guides

- <doc:Forms>
- <doc:IdentityAndTaxNumbers>
- <doc:IBANs>
- <doc:PhoneNumbers>
- <doc:LicensePlates>
- <doc:ProvincesAndDistricts>
- <doc:Addresses>
- <doc:Money>
- <doc:HolidaysAndBusinessDays>
- <doc:TurkishText>
- <doc:ValidationErrors>

### Identity

- ``TCKN``
- ``VKN``

### Contact and payment

- ``PhoneNumber``
- ``TurkishIBAN``
- ``TurkishMoney``

### Places

- ``Province``
- ``District``
- ``TurkishAddress``
- ``PostalCode``

### Dates

- ``TurkishDate``
- ``TurkishCalendar``
- ``PublicHoliday``

### Vehicles

- ``LicensePlate``

### Errors

- ``ValidationError``
