import SwiftUI
import Turkuaz

@main
struct ExampleApp: App {
    var body: some Scene {
        WindowGroup {
            ExampleView()
        }
    }
}

struct ExampleView: View {
    @State private var identity = "10000000146"
    @State private var tax = "1234567890"
    @State private var iban = "TR330006100519786457841326"
    @State private var phone = "+90 (532) 123 45 67"
    @State private var plate = "34abc123"
    @State private var amount = "1.250,50"
    @State private var date = "2026-10-29"
    @State private var province = Province.all[33]
    @State private var district: District?
    @State private var street = "Deneme Cad."
    @State private var postalCode = "34000"
    @State private var text = "ışık istanbul"

    var body: some View {
        NavigationStack {
            Form {
                NavigationLink("Örnek başvuru formu") { ApplicationForm() }
                CheckedField(title: "TC kimlik no", text: $identity, keyboard: .numberPad, details: TCKN(identity).map {
                    [Detail("Maskeli", $0.masked), Detail("Yabancı", $0.isForeignNational ? "Evet" : "Hayır")]
                })
                CheckedField(title: "Vergi no", text: $tax, keyboard: .numberPad, details: VKN(tax).map { _ in [] })
                CheckedField(title: "IBAN", text: $iban, details: TurkishIBAN(iban).map {
                    [Detail("Yazılışı", $0.formatted), Detail("Banka kodu", $0.bankCode)]
                })
                CheckedField(title: "Telefon", text: $phone, keyboard: .phonePad, details: PhoneNumber(phone).map {
                    [Detail("Yazılışı", $0.formatted), Detail("Uluslararası", $0.e164), Detail("Türü", $0.kind.name)]
                })
                CheckedField(title: "Plaka", text: $plate, details: LicensePlate(plate).map {
                    [Detail("Yazılışı", $0.formatted), Detail("İl", $0.province.name)]
                })
                CheckedField(title: "Tutar", text: $amount, details: TurkishMoney(amount).map {
                    [Detail("Yazılışı", $0.formatted), Detail("Yazıyla", $0.words())]
                })
                CheckedField(title: "Tarih", text: $date, details: TurkishDate(date).map(holidayDetails))
                Section("İl ve ilçe") {
                    Picker("İl", selection: $province) {
                        ForEach(Province.all, id: \.self) { Text($0.name) }
                    }
                    Picker("İlçe", selection: $district) {
                        Text("Seçin").tag(District?.none)
                        ForEach(District.all(in: province), id: \.self) { Text($0.name).tag(District?.some($0)) }
                    }
                }
                .onChange(of: province) { district = nil }
                if let district {
                    Section("Adres") {
                        TextField("Cadde veya sokak", text: $street)
                        TextField("Posta kodu", text: $postalCode)
                            .keyboardType(.numberPad)
                        Text(TurkishAddress(district: district, street: street, postalCode: PostalCode(postalCode)).formatted)
                    }
                }
                Section("Türkçe harfler") {
                    TextField("Metin", text: $text)
                    DetailRow(detail: Detail("Büyük harf", text.turkishUppercased()))
                    DetailRow(detail: Detail("Arama anahtarı", text.turkishSearchKey()))
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Turkuaz")
        }
    }

    private func holidayDetails(_ date: TurkishDate) -> [Detail] {
        do {
            let names = try TurkishCalendar.holidays(on: date).map { $0.isHalfDay ? "\($0.name) (13.00'ten sonra)" : $0.name }
            return [
                Detail("Resmî tatil", names.isEmpty ? "Yok" : names.joined(separator: ", ")),
                Detail("İş günü", try TurkishCalendar().isBusinessDay(date) ? "Evet" : "Hayır"),
            ]
        } catch {
            return [Detail("Resmî tatil", "\(error.year) yılı bilinmiyor")]
        }
    }
}

struct Detail: Identifiable {
    let name: String
    let value: String
    var id: String { name }

    init(_ name: String, _ value: String) {
        self.name = name
        self.value = value
    }
}

/// A text field that shows whether its value is valid, and what the package reads from it.
struct CheckedField: View {
    let title: String
    @Binding var text: String
    var keyboard: UIKeyboardType = .default
    /// `nil` when the value isn't valid.
    let details: [Detail]?

    var body: some View {
        Section(title) {
            HStack {
                TextField(title, text: $text)
                    .keyboardType(keyboard)
                if !text.isEmpty {
                    Image(systemName: details == nil ? "xmark.circle.fill" : "checkmark.circle.fill")
                        .foregroundStyle(details == nil ? .red : .green)
                        .accessibilityLabel(details == nil ? "Geçersiz" : "Geçerli")
                }
            }
            ForEach(details ?? []) { DetailRow(detail: $0) }
        }
    }
}

struct DetailRow: View {
    let detail: Detail

    var body: some View {
        LabeledContent(detail.name) {
            Text(detail.value)
                .monospacedDigit()
                .textSelection(.enabled)
        }
        .font(.subheadline)
    }
}

extension PhoneNumber.Kind {
    var name: String {
        switch self {
        case .mobile: "Cep"
        case .landline: "Sabit hat"
        case .nonGeographic: "Özel numara"
        }
    }
}
