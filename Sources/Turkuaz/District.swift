import Foundation

/// A district (ilçe) of a province.
///
/// There is no official number for a district in the source that Turkuaz uses, so a district is its province and its name together.
/// `Ereğli` in Konya and `Ereğli` in Zonguldak are two different values. It's stored the same way: `{"province": 34, "name": "Kadıköy"}`.
public struct District: Hashable, Codable, Sendable, CustomStringConvertible {
    /// The province that the district belongs to.
    public let province: Province

    /// The name as it's written in ``Province/districts``, for example `Kadıköy`.
    public let name: String

    private init(province: Province, listedName: String) {
        self.province = province
        name = listedName
    }

    /// Finds a district by its full name. Case, Turkish letters and spaces around the name don't matter, so `kadikoy` works too.
    ///
    /// Names that changed before Turkuaz 0.4.0, such as `Eyüp`, aren't covered.
    public init?(name: String, in province: Province) {
        let key = name.trimmingCharacters(in: .whitespacesAndNewlines).turkishSearchKey()
        guard let district = Self.index[key]?.first(where: { $0.province == province }) else { return nil }
        self = district
    }

    private enum CodingKeys: CodingKey {
        case province, name
    }

    /// Decodes a province and a name. The error for an unknown name doesn't contain it.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let province = try container.decode(Province.self, forKey: .province)
        guard let district = Self(name: try container.decode(String.self, forKey: .name), in: province) else {
            throw DecodingError.dataCorruptedError(forKey: .name, in: container, debugDescription: "The province has no district with this name")
        }
        self = district
    }

    /// The district and its province, for example `Kadıköy/İstanbul`.
    public var description: String { "\(name)/\(province.name)" }

    /// All 973 districts, in plate order and then in the order of the Turkish alphabet.
    public static let all = Province.all.flatMap { province in province.districts.map { District(province: province, listedName: $0) } }

    /// The districts of one province, in the order of the Turkish alphabet.
    public static func all(in province: Province) -> [District] {
        province.districts.map { District(province: province, listedName: $0) }
    }

    /// The districts with this name in every province, in plate order. It compares names like ``init(name:in:)``.
    public static func all(named name: String) -> [District] {
        index[name.trimmingCharacters(in: .whitespacesAndNewlines).turkishSearchKey()] ?? []
    }

    /// Districts by the search key of the name.
    private static let index = Dictionary(grouping: all) { $0.name.turkishSearchKey() }
}
