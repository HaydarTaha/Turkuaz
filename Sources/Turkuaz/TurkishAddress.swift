/// A postal address in Türkiye, written the way PTT, the Turkish post, asks for it.
///
/// The district always belongs to its province. The other parts are kept as they were typed: Turkuaz can't tell whether the street or the
/// building exists.
///
/// An address is personal data, so printing the value shows only the district and the province. Use `formatted` when you need all of it.
public struct TurkishAddress: Hashable, Codable, Sendable, CustomStringConvertible {
    /// The district, which also gives the province.
    public let district: District
    /// The neighbourhood or village, for example `Örnek Mah.`
    public let neighborhood: String?
    /// The street, for example `Deneme Cad.`
    public let street: String?
    /// The name of the building or housing estate, for example `Turkuaz Apt.`
    public let building: String?
    /// The number on the street door, without `No:`, for example `28/A`.
    public let number: String?
    /// The number of the flat or office, without `Daire:`, for example `5`.
    public let unit: String?
    /// It isn't compared with the district. Its ``PostalCode/province`` tells you which province it starts with.
    public let postalCode: PostalCode?

    /// Line breaks and repeated spaces become one space, and a part with nothing in it becomes `nil`.
    public init(
        district: District, neighborhood: String? = nil, street: String? = nil, building: String? = nil, number: String? = nil,
        unit: String? = nil, postalCode: PostalCode? = nil
    ) {
        self.district = district
        self.neighborhood = Self.clean(neighborhood)
        self.street = Self.clean(street)
        self.building = Self.clean(building)
        self.number = Self.clean(number)
        self.unit = Self.clean(unit)
        self.postalCode = postalCode
    }

    private enum CodingKeys: CodingKey {
        case district, neighborhood, street, building, number, unit, postalCode
    }

    /// Decodes the parts, and tidies them like the other initializer. An unknown district or a wrong postal code throws.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            district: try container.decode(District.self, forKey: .district),
            neighborhood: try container.decodeIfPresent(String.self, forKey: .neighborhood),
            street: try container.decodeIfPresent(String.self, forKey: .street),
            building: try container.decodeIfPresent(String.self, forKey: .building),
            number: try container.decodeIfPresent(String.self, forKey: .number),
            unit: try container.decodeIfPresent(String.self, forKey: .unit),
            postalCode: try container.decodeIfPresent(PostalCode.self, forKey: .postalCode))
    }

    /// The province of the district.
    public var province: Province { district.province }

    /// Up to three lines: the neighbourhood, the street with the building, and the postal code with the district and province.
    public var formatted: String { lines.joined(separator: "\n") }

    /// The same as `formatted`, on one line.
    public var singleLineFormatted: String { lines.joined(separator: " ") }

    /// Only the district and the province, for example `Kadıköy/İstanbul`.
    public var description: String { district.description }

    private var lines: [String] {
        let door = [street, building, number.map { "No: " + $0 }, unit.map { "Daire: " + $0 }]
        let place = [postalCode?.rawValue, district.description]
        return [[neighborhood], door, place].map { $0.compactMap { $0 }.joined(separator: " ") }.filter { !$0.isEmpty }
    }

    private static func clean(_ text: String?) -> String? {
        let words = (text ?? "").split(whereSeparator: \.isWhitespace)
        return words.isEmpty ? nil : words.joined(separator: " ")
    }
}
