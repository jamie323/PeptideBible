import SwiftUI

struct RetatrutideTeaser: View {
    @State private var glowPulse = false
    @State private var revealed = false

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            // Research badge
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [PBColors.moltenGold.opacity(0.3), .clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 80
                        )
                    )
                    .frame(width: 140, height: 140)
                    .scaleEffect(glowPulse ? 1.15 : 1)
                    .opacity(glowPulse ? 0.5 : 0.8)

                VStack(spacing: 4) {
                    Image(systemName: "waveform.path.ecg")
                        .font(.system(size: 40))
                        .foregroundStyle(PBColors.moltenGold)
                    Text("RESEARCH")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .foregroundStyle(PBColors.moltenGold.opacity(0.8))
                        .tracking(3)
                }
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                    glowPulse = true
                }
            }

            VStack(spacing: PBSpacing.md) {
                Text("One pipeline name in that watchlist")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, PBSpacing.lg)

                Text("Retatrutide")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(PBColors.moltenGold)

                Text("One high-profile frontier program with a strong public signal.")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // Stats teaser
                HStack(spacing: PBSpacing.lg) {
                    StatBubble(value: "Phase 3", label: "Trial Stage", color: PBColors.electricBlue)
                    StatBubble(value: "Watch", label: "Pipeline", color: PBColors.moltenGold)
                }
                .padding(.top, PBSpacing.sm)

                Text("Secret Lab tracks more names like this.")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textMuted)
                    .padding(.top, PBSpacing.md)
            }

            Spacer()
            Spacer()
        }
    }
}

struct StatBubble: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .black, design: .rounded))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(PBColors.textMuted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PBSpacing.sm)
        .background(PBColors.cardDark)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
    }
}

#Preview {
    RetatrutideTeaser()
        .background(PBColors.deepSpaceNavy)
}
