import SwiftUI

struct SecretLabSectionPreviewView: View {
    let title: String
    let subtitle: String
    let icon: String
    let highlights: [String]
    let onUnlock: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                VStack(spacing: PBSpacing.md) {
                    Text("PREVIEW")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .tracking(1.6)
                        .foregroundStyle(PBColors.moltenGold)

                    ZStack {
                        Circle()
                            .fill(PBColors.moltenGold.opacity(0.16))
                            .frame(width: 72, height: 72)
                        Image(systemName: icon)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(PBColors.moltenGold)
                    }

                    Text(title)
                        .font(PBFont.screenTitle)
                        .foregroundStyle(PBColors.textPrimary)
                        .multilineTextAlignment(.center)

                    Text(subtitle)
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, PBSpacing.lg)

                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text("What’s inside this watchlist")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.moltenGold)

                    ForEach(highlights, id: \.self) { highlight in
                        HStack(alignment: .top, spacing: PBSpacing.sm) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(PBColors.moltenGold)
                                .padding(.top, 2)
                            Text(highlight)
                                .font(PBFont.bodyMedium)
                                .foregroundStyle(PBColors.textSecondary)
                        }
                    }
                }
                .pbCard(isPremium: true)
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text("Why it matters")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.textPrimary)

                    Text("Secret Lab works best as a research watchlist. It helps you understand where attention is building without turning the app into a protocol guide or medical decision tool.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                }
                .pbCard(accent: PBColors.moltenGold)
                .padding(.horizontal)

                Button(action: onUnlock) {
                    HStack {
                        Image(systemName: "lock.open.fill")
                        Text("Unlock Full \(title)")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBGoldButtonStyle())
                .padding(.horizontal)

                Spacer(minLength: PBSpacing.xxl)
            }
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SecretLabSectionPreviewView(
            title: "Coming Next",
            subtitle: "Peptides in development & clinical trials",
            icon: "waveform.path.ecg",
            highlights: [
                "Monitor late-stage pipeline names and notable category entrants.",
                "Track where research is advancing versus staying early-stage.",
                "See why compounds are interesting before deciding whether to subscribe."
            ],
            onUnlock: {}
        )
    }
    .preferredColorScheme(.dark)
}
