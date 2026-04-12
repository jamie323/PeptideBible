import SwiftUI

// MARK: - Share Service

@MainActor
final class ShareService {
    static let shared = ShareService()

    private init() {}

    // MARK: - Share Peptide Card

    @MainActor
    func sharePeptideCard(_ peptide: Peptide) -> UIImage? {
        let card = ShareableCardView(
            peptideName: peptide.name,
            category: peptide.category.rawValue,
            evidenceScore: peptide.evidenceScore,
            elevatorPitch: peptide.elevatorPitch
        )
        .frame(width: 350)
        .background(PBColors.deepSpaceNavy)

        let renderer = ImageRenderer(content: card)
        renderer.scale = 3
        return renderer.uiImage
    }

    // MARK: - Share Text

    func peptideShareText(_ peptide: Peptide) -> String {
        """
        \(peptide.name) — \(peptide.elevatorPitch)

        Evidence Score: \(peptide.evidenceScore)/100
        Category: \(peptide.category.rawValue)

        Learn more in The Peptide Bible app
        """
    }

    // MARK: - Share Milestone

    func streakShareText(days: Int) -> String {
        "\(days)-day streak on The Peptide Bible! Tracking my peptide journey every day."
    }
}
