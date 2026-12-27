# Holidays

Where the dates in `TurkishCalendar` come from, why it works the way it does, and how to add a year.

## Fixed days

They come from [law 2429](https://www.mevzuat.gov.tr/MevzuatMetin/1.5.2429.pdf) on national and public holidays, read on 28 December 2026. Its last change came into force on 29 October 2016 with [law 6752](https://www.resmigazete.gov.tr/eskiler/2016/10/20161029-3.htm), which added 15 July. The law also says how long the religious holidays are and that half days start at 13:00.

All three covered years are after that change, so they have the same list. An earlier year would need its own: the first 15 July that was a holiday is the one in 2017, and the first 1 May the one in 2009.

## Religious holidays

The law doesn't give their dates. We take them from the Ministry of National Education's yearly circular about the school calendar, and compare them with the calendar of the Presidency of Religious Affairs (Diyanet). A date only goes in when both agree. All pages were opened on 27 December 2026.

| Year | Ramazan Bayramı, first day | Kurban Bayramı, first day | Ministry | Compared with |
| --- | --- | --- | --- | --- |
| 2025 | 30 March | 6 June | [Circular 2024/39](https://mevzuat.meb.gov.tr/dosyalar/2215.pdf) and its [calendar](https://ogm.meb.gov.tr/meb_iys_dosyalar/2024_06/10172941_20242025calismatakvimi.pdf) | [Diyanet 2025](https://vakithesaplama.diyanet.gov.tr/dinigunler.php?yil=2025) |
| 2026 | 20 March | 27 May | [Calendar](https://gebze.meb.gov.tr/meb_iys_dosyalar/2025_12/21223949_06101335_20252026egitimogretimyilicalismatakvimi.pdf) of circular 2025/61 | [Diyanet 2026](https://vakithesaplama.diyanet.gov.tr/dinigunler.php?yil=2026) |
| 2027 | 9 March | 16 May | [Calendar](https://ogm.meb.gov.tr/meb_iys_dosyalar/2026_10/6adf124463704466145949_6a685726ce555039621132_2026-2027_E%C4%9Fitim-%C3%96%C4%9Fretim_Y%C4%B1l%C4%B1_%C3%87al%C4%B1%C5%9Fma_Takvimi.pdf) of the [circular announced on 13 June 2026](https://www.meb.gov.tr/2026-2027-egitim-ogretim-yili-takvimi-aciklandi/haber/41057/tr) | [Diyanet 2027](https://vakithesaplama.diyanet.gov.tr/icerik.php?icerik=154) |

What we noticed:

- Circular 2024/39 has two slips in its text. It leaves out the word March, and it writes 2024 for June 2025. The calendar that came with it has both right.
- We only found the calendars of the circulars for 2026 and 2027, not the signed letters. [Konya's calendar](https://konya.meb.gov.tr/meb_iys_dosyalar/2025_08/01155916_20252026calismatakvimi.pdf) gives the number 2025/61. We don't have the number for 2027.
- The calendars also say how many working days each holiday takes. Five of the six numbers match ours, and the tests check them. For Kurban Bayramı in 2027 the ministry has 2.5 and the dates give 3. That looks like a slip in the ministry's note: the same calendar counts 18 working days in May 2027. The month has 21 weekdays, so the holiday takes 3 of them, as in our dates.

Diyanet's lists of public holidays for the three years have the same days as ours, half days included.

## Reuse

Article 31 of the [copyright law](https://www.mevzuat.gov.tr/MevzuatMetin/1.3.5846.pdf) (no. 5846) lets anyone copy and use laws and circulars that were officially published. That is why the dates come from the ministry's circulars.

Diyanet's site says "all rights reserved", and we found no terms of use there. It has dates up to 2035, but we copy nothing from it and only compare. More years at once would need its written permission.

This is our reading of the law, not legal advice.

## Decisions

| Question | Decision | Why |
| --- | --- | --- |
| What happens in other years? | Every function throws `UnknownYear`, also for a Sunday or 29 October | "Not a holiday" could be wrong, and one rule is easier to trust. |
| Why not calculate the religious holidays? | They are only taken from published dates | A calculated date can be a day off. |
| Why a new date type? | `TurkishDate` has no time | A `Date` can be another day in another time zone. |
| Which day is a `Date`? | The day in Europe/Istanbul, on the Gregorian calendar | The holidays are Turkey's. |
| Is the start counted? | No, but the end is | Counting then undoes adding, in both directions. |
| Is a half day a business day? | Yes, unless you change it | People work until 13:00. |
| Can adding run for a long time? | No, it stops at the first unknown year | At most three years are covered, so that is about a thousand steps. |
| Is a kind of holiday an `enum`? | No | A new law would add a case and break every `switch`. |

## Adding a year

The ministry usually publishes its circular between May and July. It covers the school year, so the one for 2027-2028 should have both religious holidays of 2028.

1. Open law 2429 again. If it changed, the fixed days need a list for each period.
2. Find the new circular on [meb.gov.tr](https://www.meb.gov.tr) and write down the first full day of both holidays. The calendar gives the whole holiday, and its first day is the half day before.
3. Compare them with Diyanet's calendar for that year. If they differ, or if one is missing, stop. Don't calculate a date.
4. Check that the circular has the whole year. Later on, a holiday can fall in the summer or a year can have the same one twice.
5. Add the dates to `religious` in `PublicHoliday.swift` and change `coveredYears`. The covered years have to follow each other without a gap.
6. Add the year to `expected` in `CalendarTests.swift`. Write it from the sources, not from the code's output.
7. Change the years in this file, the guide, both README files and the comment on `coveredYears`, with the date you opened the pages.

Do this in the summer, so that apps get the next year before they need it.
