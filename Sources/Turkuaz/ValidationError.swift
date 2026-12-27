/// Why a value isn't valid.
///
/// It never contains the value itself, so it's safe to log. A later version may add more cases.
public enum ValidationError: Error, Hashable, Sendable {
    /// There is a character that can't be in this kind of value.
    case invalidCharacters
    /// There are too few or too many characters.
    case invalidLength
    /// The start is wrong: a `TCKN` that starts with 0, an IBAN without `TR`, or a phone number with another country's code.
    case invalidPrefix
    /// The check digits don't match, which usually means a typing mistake.
    case invalidChecksum
    /// The province or area code doesn't exist.
    case unknownCode
    /// The characters are fine, but they aren't in an order that this kind of value can have.
    case invalidFormat
}

/// Decodes a raw value and validates it.
///
/// The standard library would do this too, but its error message contains the whole invalid value.
func decodeValidated<Raw: Decodable, Value>(from decoder: any Decoder, _ validate: (Raw) throws -> Value) throws -> Value {
    let raw = try decoder.singleValueContainer().decode(Raw.self)
    do {
        return try validate(raw)
    } catch {
        throw DecodingError.dataCorrupted(
            .init(codingPath: decoder.codingPath, debugDescription: "Invalid \(Value.self): \(error)", underlyingError: error))
    }
}
