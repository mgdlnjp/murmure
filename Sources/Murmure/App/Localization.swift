import Foundation

/// The app speaks French when the Mac's preferred language is French, English otherwise.
enum AppLanguage {
    static let isFrench: Bool = (Locale.preferredLanguages.first ?? "en").lowercased().hasPrefix("fr")
    static let locale = Locale(identifier: isFrench ? "fr_FR" : "en_US")
}

/// Picks the French or English version of a user-facing string.
func L(_ french: String, _ english: String) -> String {
    AppLanguage.isFrench ? french : english
}
