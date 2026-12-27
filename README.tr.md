# Turkuaz

[English](README.md)

Turkuaz; TC kimlik numarası (TCKN), vergi kimlik numarası (VKN), Türk IBAN'ı, telefon numarası ve araç plakası doğrulayan ve biçimlendiren bir Swift paketidir. 81 ili ve ilçelerini de bilir, adresleri PTT düzeninde yazar, lira tutarlarını kuruşu kuruşuna hesaplar, resmî tatilleri ve iş günlerini bilir, i, ı, I ve İ harflerini doğru çevirir, adları Türk alfabesine göre sıralar.

Her şey cihazda çalışır, ağ bağlantısı kullanmaz. Başka bir pakete bağımlı değildir ve MIT lisanslıdır.

## Kurulum

Xcode'da File > Add Package Dependencies menüsünü açıp şu adresi yapıştırın: `https://github.com/HaydarTaha/Turkuaz`

Ya da `Package.swift` dosyasındaki bağımlılıklara ekleyin:

```swift
.package(url: "https://github.com/HaydarTaha/Turkuaz", from: "0.9.1")
```

Sonra hedefinize (target) ekleyin:

```swift
.product(name: "Turkuaz", package: "Turkuaz")
```

En az iOS 15, macOS 12, tvOS 15, watchOS 8 veya visionOS 1 ve Xcode 16 gerekir.

### 1.0'ı erken deneyin

1.0.0-rc.4 bir sürüm adayıdır. Kodu 0.9.1 ile aynıdır, yani yalnızca 1.0'ı denemeye yardım etmek isterseniz gerekir. Tam olarak bu sürümü istemeniz gerekir:

```swift
.package(url: "https://github.com/HaydarTaha/Turkuaz", exact: "1.0.0-rc.4")
```

`exact` kendiliğinden güncellenmez, bu yüzden denemeniz bitince satırı eski hâline getirin. Sonucu [bu formdan](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml) Türkçe olarak yazabilirsiniz. Lütfen gerçek kişilere ait numara veya adres paylaşmayın.

## TC kimlik ve vergi numarası doğrulama

```swift
import Turkuaz

TCKN("10000000146")      // geçerli
TCKN("10000000147")      // nil, son hane yanlış
VKN("1234567890")        // geçerli
VKN("1234567891")        // nil

if let id = TCKN("100 000 001 46") {
    id.rawValue          // "10000000146"
    print(id)            // 100********
}
```

- Boşluk ve kısa çizgi yok sayılır. Başka bir karakter varsa sonuç `nil` olur.
- `TCKN`, `VKN`, `TurkishIBAN` ve `PhoneNumber` yazdırıldığında bir kısmı yıldızla gizlenir, `"\(phone)"` yazınca da. Numaranın tamamı için `rawValue`, ekranda göstermek için telefonda ve IBAN'da `formatted` kullanın. Plaka (`LicensePlate`) olduğu gibi yazdırılır.
- Faturalarda kullanılan `11111111111` ve `2222222222` geçerli numara değildir, `nil` döner. Gerekiyorsa bunlara siz izin verin.

SwiftUI'da bir alanı şöyle kontrol edebilirsiniz:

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

0.3.0 sürümünden itibaren `init(validating:)` değerin neden geçersiz olduğunu da söyler. Hata, girilen değeri içermez.

```swift
do {
    _ = try TCKN(validating: "1000000014")
} catch {
    print(error)         // invalidLength
}
```

Her tipin verebileceği hatalar [şu sayfada](Sources/Turkuaz/Turkuaz.docc/ValidationErrors.md) (İngilizce).

## IBAN doğrulama

```swift
let iban = TurkishIBAN("tr33 0006 1005 1978 6457 8413 26")
iban?.rawValue         // "TR330006100519786457841326"
iban?.formatted        // "TR33 0006 1005 1978 6457 8413 26"
iban?.bankCode         // "00061"
iban?.masked           // "TR33 **** 1326"

TurkishIBAN("TR340006100519786457841326")    // nil, kontrol haneleri yanlış
```

- Yalnızca `TR` ile başlayan 26 karakterlik IBAN'lar kabul edilir.
- Boşluklar yok sayılır, kısa çizgi kabul edilmez.
- Banka kodunu verir, bankanın adını veya SWIFT (BIC) kodunu vermez.

## Telefon, plaka ve Türkçe metin

```swift
PhoneNumber("+90 (532) 123 45 67")?.formatted    // "0532 123 45 67"
PhoneNumber("0532 123 45 67")?.e164              // "+905321234567"

LicensePlate("34abc123")?.formatted              // "34 ABC 123"
LicensePlate("34abc123")?.province.name          // "İstanbul"

"ışık istanbul".turkishUppercased()              // "IŞIK İSTANBUL"
"İSTANBUL".turkishSearchKey()                    // "istanbul"

["Zonguldak", "İzmir", "Çorum"].sorted { $0.turkishPrecedes($1) }    // Çorum, İzmir, Zonguldak
```

Sıralama 0.9.0 ile geldi ve cihazın dilinden bağımsızdır:

- Harfler Türk alfabesindeki sıradadır, q harfi p'den, w ve x harfleri v'den sonra gelir. ı, i'den önce gelir.
- â, î ve û düz harfle aynı yerdedir. Fark yalnızca geri kalanı aynı olan sözcüklerde önem taşır: `kar`, `kâr`, `karı`. Yalnızca büyük-küçük harfi farklı olanlarda küçük harf öne geçer.
- Önce boşluklar, sonra noktalama ve para birimi işaretleri, sonra rakamlar ve harfler gelir. Emoji, ≤ gibi simgeler ve başka alfabeler en sondadır. Rakamlar tek tek karşılaştırılır, yani `10`, `2`'den önce gelir.

## Para tutarları

`TurkishMoney` tutarı tam kuruş olarak tutar, bu yüzden yuvarlama hatası olmaz (0.5.0 ve sonrası):

```swift
let price = TurkishMoney("1.250,50")
price?.kurus                                     // 125050
price?.formatted                                 // "₺1.250,50"
price?.formatted(.abbreviation)                  // "1.250,50 TL"
price?.words()                                   // "bin iki yüz elli lira elli kuruş"
price?.words(joined: true)                       // "binikiyüzelli lira elli kuruş"

TurkishMoney("1.25")                             // nil
TurkishMoney("1,250.50")                         // nil
price?.multiplied(by: 3)?.formatted              // "₺3.751,50"

// %20 KDV dahil 120 liranın KDV'siz hâli
TurkishMoney(kurus: 12_000).divided(by: Decimal(string: "1.2")!, rounding: .plain)?.formatted    // "₺100,00"
```

- Nokta yalnızca binlik ayırıcı, virgül yalnızca kuruş ayırıcı sayılır. Başka türlü yazılmış bir tutar tahmin edilmez, `nil` döner. İkiden fazla ondalık basamak da kabul edilmez.
- Sonuç sığmayacak kadar büyükse hesaplama `nil` döner, uygulama çökmez.
- Yalnızca bir oranla çarparken veya bölerken yuvarlama yapılır, yöntemini siz seçersiniz.
- Bir tutarı eşit parçalara bölerseniz parçalar yuvarlandığı için toplamları birkaç kuruş farklı çıkabilir. Çözümü [rehberde](Sources/Turkuaz/Turkuaz.docc/Money.md#split-an-amount) (İngilizce).
- %20 KDV dahil bir fiyattan KDV'yi çıkarmak için `1 / 1.2` ile çarpmayın, yukarıdaki gibi 1,2'ye bölün (0.9.0 ve sonrası). Çarpınca bazı tutarlar 1 kuruş eksik çıkar.
- Tutar kuruş olarak saklanır: 1.250,50 lira, `125050` olur.
- Yazıyla tutar TDK'nin yazım kurallarına uyar. Bu, bir çekin veya faturanın hukuken geçerli olduğu anlamına gelmez.

## Resmî tatiller ve iş günleri

`TurkishCalendar`; 2025, 2026 ve 2027 yıllarının resmî tatillerini yarım günleriyle bilir (0.6.0 ve sonrası):

```swift
let calendar = TurkishCalendar()
let date = TurkishDate(year: 2026, month: 10, day: 29)!

try TurkishCalendar.holidays(in: 2026)                 // yılın bütün tatilleri
try TurkishCalendar.holidays(on: date).first?.name     // "Cumhuriyet Bayramı"
try calendar.isBusinessDay(date)                       // false
try calendar.adding(businessDays: 3, to: date)         // 2026-11-03

let monday = TurkishDate(year: 2026, month: 11, day: 2)!
try calendar.businessDays(from: date, to: monday)      // 2
```

- Bu yılların dışında `UnknownYear` hatası verir. Bilmediği bir yıl için "tatil değil" demez, dinî bayram tarihini tahmin etmez.
- `TurkishDate` saatsiz bir gündür. `TurkishDate(Date())`, cihazın saat dilimi ne olursa olsun Türkiye'deki günü verir.
- İş günü sayarken başlangıç günü sayılmaz, bitiş günü sayılır.
- Hafta sonu varsayılan olarak cumartesi ve pazardır, arife ve 28 Ekim iş günü sayılır. İkisini de değiştirebilir, `extraDaysOff` ile kendi izin günlerinizi ekleyebilirsiniz.
- İdari izinler kanunda resmî tatil olmadığı için listede yoktur. Bankaların, okulların ve mahkemelerin takvimi farklı olabilir.
- Kimin çalışacağı veya ücret alacağı konusunda bilgi vermez.

Tarihlerin kaynağı [şu sayfada](Docs/HOLIDAYS.md) (İngilizce).

## İller ve ilçeler

```swift
let province = Province(plateCode: 34)
province?.name                                   // "İstanbul"
province?.districts                              // 39 ilçe adı
Province(name: "istanbul")                       // aynı il
Province.all                                     // plaka sırasıyla 81 il
```

0.4.0 sürümünden itibaren ilçeler için `District` tipi de var. Hangi ile ait olduğunu bilir, böylece aynı adlı ilçeler karışmaz:

```swift
let istanbul = Province(plateCode: 34)!
District.all(in: istanbul)                       // 39 ilçe
District(name: "kadikoy", in: istanbul)          // Kadıköy/İstanbul
District.all(named: "Ereğli")                    // Konya ve Zonguldak'taki iki ilçe
```

Adresi parçalarıyla tutup PTT'nin istediği sırayla yazdırabilirsiniz (0.4.0 ve sonrası):

```swift
let address = TurkishAddress(
    district: District(name: "Kadıköy", in: Province(plateCode: 34)!)!,
    neighborhood: "Örnek Mah.", street: "Deneme Cad.", number: "28/A", unit: "5",
    postalCode: PostalCode("34000")
)
address.formatted
// Örnek Mah.
// Deneme Cad. No: 28/A Daire: 5
// 34000 Kadıköy/İstanbul
```

- Posta kodunun yalnızca beş haneli olduğu ve bir il koduyla başladığı kontrol edilir, adresteki ille karşılaştırılmaz. Pakette posta kodu veya mahalle listesi yoktur, çünkü PTT kendi listesinin izinsiz kopyalanmasına izin vermiyor.
- Adres yazdırıldığında (`print`) yalnızca ilçe ve il görünür.
- İl adını tam yazmak gerekir. `Urfa` ve `İçel` gibi kısa veya eski adlar `nil` döner.
- Büyükşehir olmayan 51 ilde merkez ilçenin adı `Merkez` olarak geçer.
- İlçe listesi 17 Haziran 2026 tarihli resmî cetvele dayanır. Düzeltilen adlar [veri kaynakları](Docs/DATA_SOURCES.md#districts) sayfasındadır.

## Neyi garanti etmez?

Geçerli bir değer, yalnızca kurallara uygun yazılmış demektir. Kişinin, şirketin, hesabın, telefon hattının veya aracın gerçekten var olduğunu göstermez.

## Bilmeniz gerekenler

- **0.8.0'a geçiş:** Telefon ve vergi numarası artık yazdırıldığında yıldızlı görünür. `"\(phone)"` yerine `phone.formatted`, `"\(vkn)"` yerine `vkn.rawValue` yazın. Derleyici bunu size söylemez. Böyle bir metni adreste (URL), istekte, dosyada veya sözlük anahtarında kullanıyorsanız güncellemeden önce düzeltin. [Geçiş sayfası](Docs/MIGRATION.md#from-070-or-older-to-080) bunları nasıl bulacağınızı gösterir (İngilizce).
- **0.7.0'a geçiş:** Plakanın `province` değeri artık metin değil, `Province`. İl adı için `plate.province.name` yazın. Bazı eski kodlar derlenir ama farklı çalışır, örneğin değeri `UserDefaults`'a yazan kod çöker. [Geçiş sayfasında](Docs/MIGRATION.md#from-061-or-older-to-070) hepsi var (İngilizce).
- **Eski kayıtlar:** 0.2.1 ve öncesinin kaydettiği bazı hatalı IBAN, telefon ve plakalar artık açılmaz. [Aynı sayfa](Docs/MIGRATION.md#saved-values-that-no-longer-open) hangileri olduğunu ve ne yapmanız gerektiğini anlatır (İngilizce).
- **2028 tatilleri:** Tarihler yayımlanınca yeni bir sürümle gelir. Uygulamanızı güncellemezseniz `TurkishCalendar` 2028 için hata verir. 2027'nin sonunda başlayıp 2028'e geçen iş günü hesapları da buna dahildir.
- **Bilinen riskler:** Paket çok yeni ve henüz bağımsız bir geliştiriciden geri bildirim almadı. Hepsi [bu sayfada](Docs/VERSIONING.md#known-risks) (İngilizce).
- **Geri bildirim:** Paketi denediyseniz sonucu [bu formdan](https://github.com/HaydarTaha/Turkuaz/issues/new?template=feedback.yml) Türkçe olarak yazabilirsiniz. Gerçek kişilere ait numara veya adres paylaşmayın.
- **Yardım:** Sorunuzu Türkçe olarak [issue açıp](https://github.com/HaydarTaha/Turkuaz/issues/new/choose) sorabilirsiniz. Gerçek kişilere ait numara paylaşmayın.

## Daha fazlası

Ayrıntılı rehberler İngilizcedir:

- [Form hazırlama](Sources/Turkuaz/Turkuaz.docc/Forms.md)
- [Kimlik ve vergi numaraları](Sources/Turkuaz/Turkuaz.docc/IdentityAndTaxNumbers.md)
- [IBAN](Sources/Turkuaz/Turkuaz.docc/IBANs.md)
- [Telefon numaraları](Sources/Turkuaz/Turkuaz.docc/PhoneNumbers.md)
- [İller ve ilçeler](Sources/Turkuaz/Turkuaz.docc/ProvincesAndDistricts.md)
- [Adresler](Sources/Turkuaz/Turkuaz.docc/Addresses.md)
- [Para tutarları](Sources/Turkuaz/Turkuaz.docc/Money.md)
- [Resmî tatiller ve iş günleri](Sources/Turkuaz/Turkuaz.docc/HolidaysAndBusinessDays.md)
- [Plakalar](Sources/Turkuaz/Turkuaz.docc/LicensePlates.md)
- [Türkçe metin](Sources/Turkuaz/Turkuaz.docc/TurkishText.md)

Kuralların kaynakları [README](README.md#where-the-rules-come-from) içindedir. Yanlış veya eski bir kural görürseniz lütfen bir issue açın.
