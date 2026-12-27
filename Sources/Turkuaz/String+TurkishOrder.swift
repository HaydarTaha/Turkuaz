import Foundation

extension String {
    /// Whether this text comes before the other one in a Turkish list, so `names.sorted { $0.turkishPrecedes($1) }` puts Çorum before Denizli.
    ///
    /// The order is part of Turkuaz. It's the same on every device and platform, whatever the language is.
    ///
    /// - Spaces come first, then punctuation, digits, and the letters of the Turkish alphabet with q, w and x. Everything else is at the end.
    /// - Accents such as the one in â, and then capital letters, only matter between texts that are the same without them. The plain letter and the
    ///   small letter come first.
    /// - Digits are compared one by one, so `10` comes before `2`.
    ///
    /// Two texts that Swift calls equal never come before each other. For any other two, one always comes first.
    public func turkishPrecedes(_ other: String) -> Bool {
        var left = makeIterator(), right = other.makeIterator()
        // The first difference of each kind. The letters decide as soon as they differ, and these only at the end.
        var byAccent: Bool?, byCase: Bool?
        while true {
            guard let a = left.next() else {
                if right.next() != nil { return true }
                break
            }
            guard let b = right.next() else { return false }
            guard a != b else { continue }
            let first = SortWeight(a), second = SortWeight(b)
            guard first.place == second.place else { return first.place < second.place }
            if first.place == SortWeight.unknown {
                let (a, b) = (a.lowercased(), b.lowercased())
                guard a == b else { return a.precedesInUnicode(b) }
            }
            if byAccent == nil, first.hasAccent != second.hasAccent { byAccent = second.hasAccent }
            if byCase == nil, first.isCapital != second.isCapital { byCase = second.isCapital }
        }
        return byAccent ?? byCase ?? (self != other && precedesInUnicode(other))
    }

    /// Goes by the numbers of the characters, with every accent on its own. Swift's `<` can't be used for this: it can put two texts that are equal,
    /// such as ȫ written in two ways, in different places.
    private func precedesInUnicode(_ other: String) -> Bool {
        decomposedStringWithCanonicalMapping.unicodeScalars.lexicographicallyPrecedes(other.decomposedStringWithCanonicalMapping.unicodeScalars)
    }
}

/// Where a character belongs in a Turkish list.
private struct SortWeight {
    var place: Int
    var hasAccent = false
    var isCapital = false

    /// For emoji, other scripts and everything else without a place of its own. They come last, in the order of Unicode.
    static let unknown = Int.max

    init(place: Int, hasAccent: Bool = false, isCapital: Bool = false) {
        self.place = place
        self.hasAccent = hasAccent
        self.isCapital = isCapital
    }

    init(_ character: Character) {
        if let ascii = character.asciiValue {
            self = Self.ascii[Int(ascii)]
        } else if let known = Self.known[character] {
            self = known
        } else {
            // Perhaps a letter with a mark that isn't in the table, such as é. In lower case first, because Í is the capital of í and not of ı.
            let small = character.lowercased()
            let parts = small.decomposedStringWithCanonicalMapping.unicodeScalars
            guard let first = parts.first, let base = Self.known[Character(first)] else {
                self.init(place: Self.unknown, isCapital: small != String(character))
                return
            }
            // ǘ belongs to ü and not to u.
            let letter = parts.dropFirst().lazy.map { "\(first)\($0)" }.first { $0.count == 1 && Self.known[Character($0)] != nil }
            let place = letter.flatMap { Self.known[Character($0)] }?.place ?? base.place
            self.init(place: place, hasAccent: true, isCapital: small != String(character))
        }
    }

    private static let ascii = (0..<128).map { known[Character(Unicode.Scalar($0))]! }

    /// Looking up a `Character` also finds it when its accents are separate, because Swift calls the two equal.
    private static let known: [Character: SortWeight] = {
        var known: [Character: SortWeight] = [:]
        // ASCII, Latin-1, general punctuation and currency signs. Spaces and line breaks share one place.
        for value in [0...0xBF, 0x2000...0x206F, 0x20A0...0x20CF].joined() {
            guard let scalar = Unicode.Scalar(UInt32(value)) else { continue }
            known[Character(scalar)] = SortWeight(place: scalar.properties.isWhitespace ? 0 : value + 1)
        }
        for (index, digit) in "0123456789".enumerated() { known[digit] = SortWeight(place: 0x3000 + index) }
        for (index, pair) in zip("abcçdefgğhıijklmnoöpqrsştuüvwxyz", "ABCÇDEFGĞHIİJKLMNOÖPQRSŞTUÜVWXYZ").enumerated() {
            known[pair.0] = SortWeight(place: 0x4000 + index)
            known[pair.1] = SortWeight(place: 0x4000 + index, isCapital: true)
        }
        for (small, capital, plain) in [("â", "Â", "a"), ("î", "Î", "i"), ("û", "Û", "u")] as [(Character, Character, Character)] {
            known[small] = SortWeight(place: known[plain]!.place, hasAccent: true)
            known[capital] = SortWeight(place: known[plain]!.place, hasAccent: true, isCapital: true)
        }
        return known
    }()
}
