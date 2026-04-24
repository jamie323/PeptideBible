import SwiftUI

struct SecretLabTeaser: View {
    @Binding var interested: Bool
    @State private var glowPulse = false

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            // Lab icon
            ZStack {
                Circle()
                    .fill(PBColors.moltenGold.opacity(0.1))
                    .frame(width: 120, height: 120)
                    .scaleEffect(glowPulse ? 1.2 : 1)
                    .opacity(glowPulse ? 0.3 : 0.8)

                Image(systemName: "flask.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(PBColors.moltenGold)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                    glowPulse = true
                }
            }

            VStack(spacing: PBSpacing.md) {
                Text("Want the frontier watchlist too?")
                    .font(PBFont.screenTitle)
                    .foregroundStyle(PBColors.moltenGold)
                    .multilineTextAlignment(.center)

                Text("Secret Lab tracks emerging compounds and pipeline shifts.")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // Teaser items
                VStack(spacing: PBSpacing.sm) {
                    TeaserItem(text: "Next-gen metabolic programs")
                    TeaserItem(text: "Weekly watch updates")
                }
            }

            Button {
                withAnimation { interested.toggle() }
            } label: {
                HStack {
                    Image(systemName: interested ? "checkmark.circle.fill" : "circle")
                    Text(interested ? "Keep me posted" : "Show Secret Lab")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(PBGoldButtonStyle())
            .padding(.horizontal, PBSpacing.xl)

            Spacer()
            Spacer()
        }
    }
}

struct TeaserItem: View {
    let text: String

    var body: some View {
        HStack(spacing: PBSpacing.sm) {
            Image(systemName: "eye.fill")
                .font(.caption)
                .foregroundStyle(PBColors.moltenGold)
            Text(text)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textPrimary)
            Spacer()
        }
        .padding(.horizontal, PBSpacing.xl)
    }
}
