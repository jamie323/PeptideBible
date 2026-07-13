import SwiftUI

struct SecretLabSectionPreviewView: View {
    let title: String
    let subtitle: String
    let icon: String
    let highlights: [String]
    let onUnlock: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: PB.Space.s6) {
                VStack(spacing: PB.Space.s4) {
                    Text("PREVIEW")
                        .font(.system(size: 11, weight: .black, design: .monospaced))
                        .tracking(1.6)
                        .foregroundStyle(PB.Gold.g500)

                    ZStack {
                        Circle()
                            .fill(PB.Gold.g500.opacity(0.16))
                            .frame(width: 72, height: 72)
                        Image(systemName: icon)
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(PB.Gold.g500)
                    }

                    Text(title)
                        .font(PBType.title1)
                        .foregroundStyle(PB.Text.primary)
                        .multilineTextAlignment(.center)

                    Text(subtitle)
                        .font(PBType.bodySmall)
                        .foregroundStyle(PB.Text.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, PB.Space.s6)

                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text("What’s inside this watchlist")
                        .font(PBType.title2)
                        .foregroundStyle(PB.Gold.g500)

                    ForEach(highlights, id: \.self) { highlight in
                        HStack(alignment: .top, spacing: PB.Space.s2) {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(PB.Gold.g500)
                                .padding(.top, 2)
                            Text(highlight)
                                .font(PBType.bodySmall)
                                .foregroundStyle(PB.Text.secondary)
                        }
                    }
                }
                .pbCard(isPremium: true)
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text("Why it matters")
                        .font(PBType.title2)
                        .foregroundStyle(PB.Text.primary)

                    Text("Secret Lab works best as a research watchlist. It helps you understand where attention is building without turning the app into a protocol guide or medical decision tool.")
                        .font(PBType.bodySmall)
                        .foregroundStyle(PB.Text.secondary)
                }
                .pbCard(accent: PB.Gold.g500)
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

                Spacer(minLength: PB.Space.s9)
            }
        }
        .background(PB.Section.deepSpaceNavy)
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
