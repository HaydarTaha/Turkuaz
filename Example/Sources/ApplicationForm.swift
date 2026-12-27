import SwiftUI
import Turkuaz

/// What the form gives you: every value is already valid, so nothing has to be checked again.
struct Application {
    let identity: TCKN
    let phone: PhoneNumber
    let iban: TurkishIBAN
    let district: District
}

/// A form with the usual Turkish fields. It says what is wrong once you leave a field or press the button, not while you are still typing.
struct ApplicationForm: View {
    enum Field: Hashable {
        case identity, phone, iban
    }

    @State private var identity = ""
    @State private var phone = ""
    @State private var iban = ""
    @State private var province: Province?
    @State private var district: District?
    /// The fields that may show an error.
    @State private var visited: Set<Field> = []
    @State private var needsDistrict = false
    @State private var sent: Application?
    @FocusState private var focus: Field?

    var body: some View {
        Form {
            Section {
                field("TC kimlik no", text: $identity, .identity, keyboard: .numberPad)
                field("Cep telefonu", text: $phone, .phone, keyboard: .phonePad)
                field("IBAN", text: $iban, .iban, keyboard: .asciiCapable)
            } footer: {
                Text("Yalnızca uydurma değerler girin. Hiçbir şey kaydedilmez veya gönderilmez.")
            }
            Section {
                Picker("İl", selection: $province) {
                    Text("Seçin").tag(Province?.none)
                    ForEach(Province.all, id: \.self) { Text($0.name).tag(Province?.some($0)) }
                }
                if let province {
                    Picker("İlçe", selection: $district) {
                        Text("Seçin").tag(District?.none)
                        ForEach(District.all(in: province), id: \.self) { Text($0.name).tag(District?.some($0)) }
                    }
                }
                if needsDistrict, district == nil { problemText("İl ve ilçe seçin.") }
            }
            Button("Gönder", action: send)
        }
        .textInputAutocapitalization(.characters)
        .autocorrectionDisabled()
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Başvuru")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: province) { district = nil }
        .onChange(of: focus) { left, _ in
            guard let left else { return }
            visited.insert(left)
            tidy(left)
        }
        .alert("Form geçerli", isPresented: Binding(get: { sent != nil }, set: { if !$0 { sent = nil } }), presenting: sent) { _ in
            Button("Tamam") {}
        } message: {
            // Only masked values, because an alert is easy to read over someone's shoulder.
            Text("\($0.identity.masked)\n\($0.phone.masked)\n\($0.iban.masked)\n\($0.district.description)")
        }
    }

    @ViewBuilder
    private func field(_ title: String, text: Binding<String>, _ field: Field, keyboard: UIKeyboardType) -> some View {
        VStack(alignment: .leading) {
            TextField(title, text: text)
                .keyboardType(keyboard)
                .focused($focus, equals: field)
            if visited.contains(field), focus != field, let problem = problem(field) { problemText(problem) }
        }
    }

    private func problemText(_ text: String) -> some View {
        Text(text).font(.footnote).foregroundStyle(.red)
    }

    /// Writes a valid value the usual way. An invalid one stays as it was typed, so that it can be corrected.
    private func tidy(_ field: Field) {
        switch field {
        case .identity: identity = TCKN(identity)?.rawValue ?? identity
        case .phone: phone = PhoneNumber(phone)?.formatted ?? phone
        case .iban: iban = TurkishIBAN(iban)?.formatted ?? iban
        }
    }

    /// What to tell the person, or `nil` if the field is fine.
    private func problem(_ field: Field) -> String? {
        do {
            switch field {
            case .identity:
                _ = try TCKN(validating: identity)
            case .phone:
                guard try PhoneNumber(validating: phone).kind == .mobile else { return "Bu bir cep telefonu numarası değil." }
            case .iban:
                _ = try TurkishIBAN(validating: iban)
            }
            return nil
        } catch {
            switch (field, error) {
            case (.identity, .invalidLength): return "TC kimlik numarası 11 haneli olmalı."
            case (.phone, .invalidLength): return "Numarayı alan koduyla birlikte yazın."
            case (.iban, .invalidLength): return "IBAN 26 karakter olmalı."
            case (.iban, .invalidPrefix): return "Türk IBAN'ı TR ile başlar."
            case (_, .invalidCharacters): return "Burada olamayacak bir karakter var."
            case (_, .invalidChecksum): return "Yazım hatası var gibi görünüyor, kontrol edin."
            default: return "Bu değer geçerli değil, kontrol edin."
            }
        }
    }

    private func send() {
        if let focus { tidy(focus) }
        visited = [.identity, .phone, .iban]
        needsDistrict = true
        focus = nil
        guard [Field.identity, .phone, .iban].allSatisfy({ problem($0) == nil }), let district,
              let identity = TCKN(identity), let phone = PhoneNumber(phone), let iban = TurkishIBAN(iban)
        else { return }
        sent = Application(identity: identity, phone: phone, iban: iban, district: district)
    }
}
