/// Reads typed input as digits, ignoring the separators people use. Returns `nil` if anything else is in there.
///
/// Only ASCII digits count: `Character.isNumber` would also let through characters such as "٣" and "½".
func digits(in text: String, ignoring separators: Set<Character> = [" ", "\u{A0}", "-"]) -> [Int]? {
    var result: [Int] = []
    for character in text where !separators.contains(character) {
        guard character.isASCII, let digit = character.wholeNumberValue else { return nil }
        result.append(digit)
    }
    return result
}

extension Array where Element == Int {
    var text: String { map(String.init).joined() }
}

extension String {
    /// The text without the spaces and line breaks around it, which copied text often has. Those inside stay.
    var trimmed: String {
        // Not by character, because a space with an accent on top would count as a space.
        var scalars = unicodeScalars.drop { $0.properties.isWhitespace }
        while let last = scalars.last, last.properties.isWhitespace { scalars.removeLast() }
        return String(scalars)
    }

    /// Splits the text into groups of the given sizes, with a space between them.
    func grouped(_ sizes: [Int]) -> String {
        var rest = self[...]
        var groups: [Substring] = []
        for size in sizes where !rest.isEmpty {
            groups.append(rest.prefix(size))
            rest = rest.dropFirst(size)
        }
        return groups.joined(separator: " ")
    }
}
