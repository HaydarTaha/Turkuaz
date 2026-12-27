# Data sources

Where each rule and list in Turkuaz comes from, and what the source allows. Every link was opened and compared with the code on 27 December 2026, unless the row says something else.

## In the package today

| What | Source | Status |
| --- | --- | --- |
| `TurkishIBAN` layout and reserved digit | Central bank [communiqué 2008/6](https://www.resmigazete.gov.tr/eskiler/2008/10/20081010-8.htm) and its [2021 amendment](https://www.resmigazete.gov.tr/eskiler/2021/08/20210805-17.htm) | Official. Checked for 0.1.2 on 26 December 2026. |
| `TurkishIBAN` check digits, 02 to 98 | [Annex 2 of the same communiqué](https://www.tcmb.gov.tr/wps/wcm/connect/c8357e06-1ab6-4c49-8352-7b9c19fcb77e/Teblig%2B2021.pdf?MOD=AJPERES), in the central bank's copy | Official. They are 98 minus the remainder of a division by 97. |
| `PhoneNumber` area codes | BTK, [geographic numbers](https://www.btk.gov.tr/cografi-numaralar) | Official. The 82 codes on the page match the code. We add 392 for Northern Cyprus, which isn't on that page. |
| `PhoneNumber` kinds, and the codes that start with 8 or 9 | BTK, [general numbering plan](https://www.btk.gov.tr/genel-numaralandirma-plani), dated 17 November 2026 | Official. The plan lists 512, 570 to 575 and 594 next to the mobile codes, with what they are for. It leaves out 592. The [2013 change](https://www.resmigazete.gov.tr/eskiler/2013/02/20130224-7.htm) to the numbering regulation gives it to satellite phones. |
| `LicensePlate` layouts | [Vehicle registration regulation](https://www.mevzuat.gov.tr/MevzuatMetin/yonetmelik/7.5.24356.htm), article 34 | Official. |
| `Province` names and codes, also in `LicensePlate.provinces` | The same regulation, [annex 6](https://www.mevzuat.gov.tr/MevzuatMetin/yonetmelik/7.5.24356-Ek.doc) | Official. All 81 codes and names match. The annex is a picture in capital letters, so the spelling in lower case is ours. |
| `Province.districts` and `District` | Annex II of the [regulation on provincial administrators](https://www.mevzuat.gov.tr/MevzuatMetin/21.5.8610782.htm) (no. 86/10782), last changed on 17 June 2026 by [communiqué 2026/1](https://www.resmigazete.gov.tr/eskiler/2026/06/20260617-3.htm) | Official, with the corrections below. |
| `PostalCode`, and the lines of a `TurkishAddress` | PTT, [address instruction](https://www.lexpera.com.tr/mevzuat/tebligler/adres-standarti-uygulama-talimati-1) of 16 July 2018, items 3.14, 5.1 and 5.3.1 | Official, read on a legal publisher's site. PTT's [page at the Universal Postal Union](https://www.upu.int/UPU/media/upu/PostalEntitiesFiles/addressingUnit/turEn.pdf) has the same lines. Neither one says how to write the labels, so `No:` and `Daire:` are ours. |
| `TurkishMoney`, place of the lira sign | Central bank, [questions about the lira sign](https://www.tcmb.gov.tr/wps/wcm/connect/TR/TCMB+TR/Main+Menu/Banka+Hakkinda/Sikca+Sorulan+Sorular/TL+Simgesi) | Official. On the left, without a space. |
| `TurkishMoney`, dot, comma and words | Turkish Language Institute (TDK), [writing numbers](https://tdk.gov.tr/icerik/yazim-kurallari/sayilarin-yazilisi/), rules 2, 3, 7 and 8 | Official. Rule 3 asks for joined words on commercial papers. |
| `TurkishCalendar`, fixed days, half days and lengths | [Law 2429](https://www.mevzuat.gov.tr/MevzuatMetin/1.5.2429.pdf) on national and public holidays | Official. Last changed on 29 October 2016. Read again on 28 December 2026. |
| `TurkishCalendar`, dates of the religious holidays | The education ministry's yearly circulars about the school calendar | Official. [Holidays](HOLIDAYS.md) has a link for each year. |
| `TCKN` and `VKN` check digits | None found | The widely known calculations. No official text was found that explains them. |
| Order of the letters in `turkishPrecedes` | [Unicode's rules for Turkish](https://github.com/unicode-org/cldr/blob/main/common/collation/tr.xml), read on 27 December 2026 | Not from a Turkish authority. We found no official text of today about sorting. The table in the [law of 1928](https://www.mevzuat.gov.tr/MevzuatMetin/1.3.1353.pdf) (no. 1353) has İ before I, and Unicode and our district lists have ı before i. The places of q, w, x and of everything that isn't a letter are our choice, close to Unicode's. The place of Î is our choice too, and here we differ: Unicode sorts it with ı, and we keep it with î. |
| Turkish upper and lower case | Foundation, with the `tr_TR` locale | Comes from the platform, not from this package. |

The regulation for plates changes on 1 January 2027 (Official Gazette 33457, 11 December 2026). The change covers sizes, colours and security marks. The six layouts in article 34 stay the same.

## Districts

The annex sorts districts into classes, and each class lists them by province. We put them together by province and made these changes:

- **Central districts:** the annex leaves out the 51 provinces' central districts, because the governor runs them. We add each as `Merkez`. 922 and 51 make 973.
- **A missing comma:** the annex has `Sultangazi Şile` in İstanbul. Those are two districts.
- **Names:** the annex has typos, old names and spellings that differ from the ones in use. We follow the district governor's own website, opened on 27 December 2026.

| Province | In the annex | In the package | Governor's website |
| --- | --- | --- | --- |
| Afyonkarahisar | Sultanbağı | Sultandağı | [sultandagi.gov.tr](https://www.sultandagi.gov.tr) |
| Ağrı | Doğubeyazıt | Doğubayazıt | [dogubayazit.gov.tr](https://www.dogubayazit.gov.tr) |
| Ankara | Kazan | Kahramankazan | [kahramankazan.gov.tr](https://www.kahramankazan.gov.tr), renamed by [law 6752](https://www.resmigazete.gov.tr/eskiler/2016/10/20161029-3.htm) |
| Bilecik | Bozhüyük | Bozüyük | [bozuyuk.gov.tr](https://www.bozuyuk.gov.tr) |
| Gaziantep | Islahiye | İslahiye | [islahiye.gov.tr](https://www.islahiye.gov.tr) |
| Gaziantep | Şehitkâmil | Şehitkamil | [sehitkamil.gov.tr](https://www.sehitkamil.gov.tr) |
| İstanbul | Eyüp | Eyüpsultan | [eyupsultan.gov.tr](https://www.eyupsultan.gov.tr) |
| İstanbul | Kâğıthane | Kağıthane | [kagithane.gov.tr](https://www.kagithane.gov.tr) |
| Karaman | Kâzımkarabekir | Kazımkarabekir | [kazimkarabekir.gov.tr](https://www.kazimkarabekir.gov.tr) |
| Kırıkkale | Bahşili | Bahşılı | [bahsili.gov.tr](https://www.bahsili.gov.tr) |
| Siirt | Aydınlar and Tillo, the same district | Tillo | [tillo.gov.tr](https://www.tillo.gov.tr) |
| Tunceli | Nazimiye | Nazımiye | [nazimiye.gov.tr](https://www.nazimiye.gov.tr) |

[Scripts/update_districts.py](../Scripts/update_districts.py) makes the list from the downloaded page, with these changes. The page of 27 December 2026 has the SHA-256 `55d9917e9f6302951347e8296a99cb94bfca48978ee5ab5c50c4dd1efd85f5e7`.

The result was compared with the 2025 list of [TurkiyeAPI](https://github.com/ubeydeozdmr/turkiye-api), and every name matched. Nothing was copied from there.

## Reuse

Article 31 of the [copyright law](https://www.mevzuat.gov.tr/MevzuatMetin/1.3.5846.pdf) (no. 5846) lets anyone copy, distribute and adapt laws, regulations, communiqués and circulars that were officially published. The IBAN, plate, province, district and holiday rows above rely on it. The BTK pages aren't in the Official Gazette; from them we use only the codes themselves.

This is our reading of the law, not legal advice.

## Looked at, but not used

| What | Source | Why not |
| --- | --- | --- |
| Districts | [TurkiyeAPI](https://github.com/ubeydeozdmr/turkiye-api) | Only used for cross-checking. The MIT licence covers the project, but the data comes from TÜİK, PTT and others, and their terms aren't stated. |
| Districts | [open-admin-data](https://github.com/open-admin-data/turkey-administrative-divisions) | Says CC BY 4.0 but names no source, and many names have lost their Turkish letters (`Adiyaman`). |
| Districts | TÜİK | No reuse terms were found. |
| Bank names for `bankCode` | Central bank, [members of the FAST system](https://www.tcmb.gov.tr/wps/wcm/connect/fast/katilimcilar) | The [terms of use](https://www.tcmb.gov.tr/wps/wcm/connect/TR/TCMB+TR/Bottom+Menu/Diger/Kullanim+Sartlari) ask for written permission for commercial use. The MIT licence allows commercial use, so the two don't fit together. |
| Religious holidays up to 2035 | Presidency of Religious Affairs, [religious days](https://vakithesaplama.diyanet.gov.tr) | Only used for comparing. The site says "all rights reserved", and no terms of use were found. |
| Postal codes and neighbourhoods | PTT, [postal code search](https://postakodu.ptt.gov.tr) | PTT's [legal notice](https://www.ptt.gov.tr/yasal-uyari) doesn't allow copying or distributing anything on its site without permission. It would need written permission. |
| MERSİS number of a company | [Trade registry regulation](https://www.mevzuat.gov.tr/MevzuatMetin/21.5.20124093.pdf) and the [trade ministry](https://ticaret.gov.tr/ic-ticaret/sikca-sorulan-sorular/ticaret-sicili) (question 6), read on 27 December 2026 | It has 16 digits and is made from an identity number or a tax number, with a "special algorithm" that neither page describes. Only the length could be checked, and calling such a number valid would promise too much. |
| Regions of the provinces | [Cabinet decree 2002/4720](https://www.resmigazete.gov.tr/eskiler/2002/09/20020922.htm), Official Gazette of 22 September 2002, no. 24884, read on 27 December 2026 | Its table puts the 81 provinces in 12 regions for statistics, but most people expect the seven geographic regions. We found no official list that puts every province in one of those seven. We didn't check if the table has changed since 2002, or if it may be reused. |

## Updating

1. Open the source again and compare it with the code.
2. Change the code and its tests in the same pull request.
3. Update the row here, with the new date.

For districts, download the page and run the script. It shows what would change, and with `--write` it changes the Swift file. It stops when the page has a name that it can't explain, or when a correction isn't needed any more. Nothing runs it automatically, so a list never changes without a review.

For holidays, follow [Adding a year](HOLIDAYS.md#adding-a-year) every summer.

Tests use made-up values, never real people's data.
