/// A Turkish licence plate: a province code, one to three letters, then digits.
///
/// Covers the six layouts in article 34 of the vehicle registration regulation. Police and diplomatic plates share them,
/// so they are accepted too. Military, protocol, name and work machine plates aren't covered.
public struct LicensePlate: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// The plate without spaces, for example `34ABC123`.
    public let rawValue: String
    /// The province code, from 1 to 81.
    public let provinceCode: Int
    public let letters: String
    public let number: String

    public init?(rawValue: String) {
        let compact = rawValue.filter { $0 != " " && $0 != "\u{A0}" && $0 != "-" }
        // Plates have a plain I and never İ. Turkish keyboards make it easy to type either, so both are read as I.
        let characters = compact.map { $0 == "ı" || $0 == "İ" ? "I" : Character($0.isASCII ? $0.uppercased() : String($0)) }

        let province = characters.prefix(2)
        let letters = characters.dropFirst(2).prefix { !$0.isWholeNumber }
        let number = characters.dropFirst(2 + letters.count)

        guard province.allSatisfy({ ("0"..."9").contains($0) }), let code = Int(String(province)), Self.provinces.indices.contains(code - 1),
              letters.allSatisfy({ ("A"..."Z").contains($0) && !["Q", "W", "X"].contains($0) }),
              number.allSatisfy({ ("0"..."9").contains($0) }), number.contains(where: { $0 != "0" }),
              Self.digitCounts[letters.count]?.contains(number.count) == true
        else { return nil }

        self.provinceCode = code
        self.letters = String(letters)
        self.number = String(number)
        self.rawValue = String(characters)
    }

    public init?(_ text: String) {
        self.init(rawValue: text)
    }

    /// The province the vehicle was registered in, for example `İstanbul`.
    public var province: String { Self.provinces[provinceCode - 1] }

    /// The plate as it's printed, for example `34 ABC 123`.
    public var formatted: String { "\(rawValue.prefix(2)) \(letters) \(number)" }

    public var description: String { formatted }

    /// How many digits can follow one, two or three letters.
    private static let digitCounts: [Int: ClosedRange<Int>] = [1: 4...5, 2: 3...4, 3: 2...3]

    /// Province names in plate order, starting with 01.
    public static let provinces = [
        "Adana", "Adıyaman", "Afyonkarahisar", "Ağrı", "Amasya", "Ankara", "Antalya", "Artvin", "Aydın", "Balıkesir",
        "Bilecik", "Bingöl", "Bitlis", "Bolu", "Burdur", "Bursa", "Çanakkale", "Çankırı", "Çorum", "Denizli",
        "Diyarbakır", "Edirne", "Elazığ", "Erzincan", "Erzurum", "Eskişehir", "Gaziantep", "Giresun", "Gümüşhane", "Hakkâri",
        "Hatay", "Isparta", "Mersin", "İstanbul", "İzmir", "Kars", "Kastamonu", "Kayseri", "Kırklareli", "Kırşehir",
        "Kocaeli", "Konya", "Kütahya", "Malatya", "Manisa", "Kahramanmaraş", "Mardin", "Muğla", "Muş", "Nevşehir",
        "Niğde", "Ordu", "Rize", "Sakarya", "Samsun", "Siirt", "Sinop", "Sivas", "Tekirdağ", "Tokat",
        "Trabzon", "Tunceli", "Şanlıurfa", "Uşak", "Van", "Yozgat", "Zonguldak", "Aksaray", "Bayburt", "Karaman",
        "Kırıkkale", "Batman", "Şırnak", "Bartın", "Ardahan", "Iğdır", "Yalova", "Karabük", "Kilis", "Osmaniye",
        "Düzce",
    ]
}
