import Foundation

private let turkish = Locale(identifier: "tr_TR")

extension String {
    /// Uppercases with Turkish rules whatever the device language is: `ışık istanbul` becomes `IŞIK İSTANBUL`.
    public func turkishUppercased() -> String {
        uppercased(with: turkish)
    }

    /// Lowercases with Turkish rules whatever the device language is: `IŞIK İSTANBUL` becomes `ışık istanbul`.
    public func turkishLowercased() -> String {
        lowercased(with: turkish)
    }

    /// A plain form for matching in search, so that `Istanbul`, `ISTANBUL` and `İstanbul` are all `istanbul`.
    ///
    /// Use it on both the text and what the person typed. It drops the difference between letters like ş and s, so don't show it.
    public func turkishSearchKey() -> String {
        turkishLowercased()
            .replacingOccurrences(of: "ı", with: "i")
            .folding(options: .diacriticInsensitive, locale: turkish)
    }
}
