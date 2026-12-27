# Data sources

Where each rule and list in Turkuaz comes from, and what the source allows. Every link was opened and compared with the code on 27 December 2026, unless the row says something else.

## In the package today

| What | Source | Status |
| --- | --- | --- |
| `TurkishIBAN` layout and reserved digit | Central bank [communiqué 2008/6](https://www.resmigazete.gov.tr/eskiler/2008/10/20081010-8.htm) and its [2021 amendment](https://www.resmigazete.gov.tr/eskiler/2021/08/20210805-17.htm) | Official. Checked for 0.1.2 on 26 December 2026. |
| `PhoneNumber` area codes | BTK, [geographic numbers](https://www.btk.gov.tr/cografi-numaralar) | Official. The 82 codes on the page match the code. We add 392 for Northern Cyprus, which isn't on that page. |
| `PhoneNumber` kinds | BTK, [general numbering plan](https://www.btk.gov.tr/genel-numaralandirma-plani) | Official for 512 and 594. The page doesn't mention 592, which the code treats as a satellite range. |
| `LicensePlate` layouts | [Vehicle registration regulation](https://www.mevzuat.gov.tr/MevzuatMetin/yonetmelik/7.5.24356.htm), article 34 | Official. |
| `LicensePlate.provinces` | The same regulation, [annex 6](https://www.mevzuat.gov.tr/MevzuatMetin/yonetmelik/7.5.24356-Ek.doc) | Official. All 81 codes and names match. The annex is a picture in capital letters, so the spelling in lower case is ours. |
| `TCKN` and `VKN` check digits | None found | The widely known calculations. No official text was found that explains them. |
| Turkish upper and lower case | Foundation, with the `tr_TR` locale | Comes from the platform, not from this package. |

The regulation for plates changes on 1 January 2027 (Official Gazette 33457, 11 December 2026). The change covers sizes, colours and security marks. The six layouts in article 34 stay the same.

## Reuse

Article 31 of the [copyright law](https://www.mevzuat.gov.tr/MevzuatMetin/1.3.5846.pdf) (no. 5846) lets anyone copy, distribute and adapt laws, regulations and communiqués that were officially published. The IBAN, plate and province rows above rely on it. The BTK pages aren't in the Official Gazette; from them we use only the codes themselves.

This is our reading of the law, not legal advice.

## Candidates for later

Nothing in this section is in the package.

| What | Source | Finding |
| --- | --- | --- |
| Districts | Annex II of the [regulation on provincial administrators](https://www.mevzuat.gov.tr/MevzuatMetin/21.5.8610782.htm) (no. 86/10782), last changed on 17 June 2026 by [communiqué 2026/1](https://www.resmigazete.gov.tr/eskiler/2026/06/20260617-3.htm) | The best source found. It lists districts by province and falls under article 31. It leaves out the 51 central districts, and it has typos and old names, so it needs a short list of corrections. |
| Districts | [TurkiyeAPI](https://github.com/ubeydeozdmr/turkiye-api) | Good for cross-checking. The MIT licence covers the project, but the data comes from TÜİK, PTT and others, and their terms aren't stated. Not for copying. |
| Districts | [open-admin-data](https://github.com/open-admin-data/turkey-administrative-divisions) | Says CC BY 4.0 but names no source, and many names have lost their Turkish letters (`Adiyaman`). Not for copying. |
| Districts | TÜİK | No reuse terms were found, so it isn't used. |

## Updating

1. Open the source again and compare it with the code.
2. Change the code and its tests in the same pull request.
3. Update the row here, with the new date.

Tests use made-up values, never real people's data.
