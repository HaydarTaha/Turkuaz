/// Why a value isn't valid.
///
/// It never contains the value itself, so it's safe to log. A version before 1.0 may add more cases. From 1.0 on, only a new major version can.
public enum ValidationError: Error, Hashable, Sendable {
    /// There is a character that can't be in this kind of value.
    case invalidCharacters
    /// There are too few or too many characters, or an amount of money is too large.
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
/// The standard library would do this too, but its error message contains the whole invalid value. So does Foundation's message for a number
/// that isn't whole or is too large.
func decodeValidated<Raw: Decodable, Value>(from decoder: any Decoder, _ validate: (Raw) throws -> Value) throws -> Value {
    let raw: Raw
    do {
        raw = try decoder.singleValueContainer().decode(Raw.self)
    } catch let error as DecodingError {
        // The other cases, such as a wrong type or a missing value, don't contain it.
        guard case .dataCorrupted = error else { throw error }
        throw unreadable(Value.self, at: decoder.codingPath)
    } catch {
        throw unreadable(Value.self, at: decoder.codingPath)
    }
    do {
        return try validate(raw)
    } catch {
        throw DecodingError.dataCorrupted(
            .init(codingPath: decoder.codingPath, debugDescription: "Invalid \(Value.self): \(error)", underlyingError: error))
    }
}

private func unreadable(_ type: Any.Type, at path: [any CodingKey]) -> DecodingError {
    .dataCorrupted(.init(codingPath: path, debugDescription: "Invalid \(type): it can't be read"))
}
