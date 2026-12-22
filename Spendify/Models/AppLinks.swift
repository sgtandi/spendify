import SwiftUI

enum AppLinks {
    static let support = URL(string: "https://sgtandi.github.io/spendify/")!
    static let privacy = URL(string: "https://sgtandi.github.io/spendify/privacy.html")!
    static let terms = URL(string: "https://sgtandi.github.io/spendify/terms.html")!

    /// Fills the Terms and Privacy placeholders with underlined links.
    static func legalNote(_ template: String) -> AttributedString {
        let markdown = template
            .replacingOccurrences(of: "{terms}", with: terms.absoluteString)
            .replacingOccurrences(of: "{privacy}", with: privacy.absoluteString)
        guard var note = try? AttributedString(markdown: markdown) else {
            return AttributedString(template)
        }
        for run in note.runs where run.link != nil {
            note[run.range].underlineStyle = .single
        }
        return note
    }
}
