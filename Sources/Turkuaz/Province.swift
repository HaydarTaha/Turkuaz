import Foundation

/// One of the 81 provinces of Türkiye.
///
/// It's stored as its plate code, because a province keeps that number even if its name changes.
public struct Province: RawRepresentable, Hashable, Codable, Sendable, CustomStringConvertible {
    /// The plate code, from 1 to 81.
    public let rawValue: Int

    /// Accepts the plate codes from 1 to 81, and throws `ValidationError.unknownCode` for the others.
    public init(validating plateCode: Int) throws(ValidationError) {
        guard (1...Self.names.count).contains(plateCode) else { throw .unknownCode }
        rawValue = plateCode
    }

    /// Accepts the plate codes from 1 to 81, and returns `nil` for the others.
    public init?(rawValue: Int) {
        guard let value = try? Self(validating: rawValue) else { return nil }
        self = value
    }

    /// Decodes a plate code. The error for an invalid one doesn't contain it.
    public init(from decoder: any Decoder) throws {
        self = try decodeValidated(from: decoder) { (plateCode: Int) in try Self(validating: plateCode) }
    }

    /// The same as `init(rawValue:)`.
    public init?(plateCode: Int) {
        self.init(rawValue: plateCode)
    }

    /// Finds a province by its full name. Case, Turkish letters and spaces around the name don't matter, so `istanbul` and `ISTANBUL` both work.
    ///
    /// Short and old names such as `Urfa` and `İçel` aren't covered.
    public init?(name: String) {
        guard let code = Self.codes[name.trimmingCharacters(in: .whitespacesAndNewlines).turkishSearchKey()] else { return nil }
        self.init(rawValue: code)
    }

    /// The number that licence plates from this province start with, for example 34.
    public var plateCode: Int { rawValue }

    /// The name, for example `İstanbul`.
    public var name: String { Self.names[rawValue - 1] }

    /// The names of the districts, in the order of the Turkish alphabet.
    ///
    /// In the 51 provinces without a metropolitan municipality, the central district is called `Merkez`.
    /// Some names, such as `Merkez` and `Ereğli`, are in more than one province. Use ``District`` when you need to tell them apart.
    public var districts: [String] { Self.districtNames[rawValue - 1] }

    /// The same as `name`.
    public var description: String { name }

    /// All 81 provinces in plate order, starting with Adana.
    public static let all = names.indices.compactMap { Province(rawValue: $0 + 1) }

    /// Plate codes by the search key of the name.
    private static let codes = Dictionary(uniqueKeysWithValues: names.enumerated().map { ($1.turkishSearchKey(), $0 + 1) })

    static let names = [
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
