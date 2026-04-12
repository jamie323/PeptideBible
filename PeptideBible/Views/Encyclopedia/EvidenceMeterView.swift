import SwiftUI

struct EvidenceMeterView: View {
    let score: Int // 1-100
    var showLabel: Bool = true

    @State private var animatedScore: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.xs) {
            if showLabel {
                HStack {
                    Text("Evidence Score")
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.textSecondary)
                    Spacer()
                    Text(strengthLabel)
                        .font(PBFont.labelMicro)
                        .foregroundStyle(strengthColor)
                }
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(PBColors.cardDarkElevated)
                        .frame(height: 8)

                    // Filled portion
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: gradientColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * animatedScore / 100, height: 8)
                        .shadow(color: strengthColor.opacity(0.4), radius: 4)
                }
            }
            .frame(height: 8)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7)) {
                animatedScore = CGFloat(score)
            }
        }
    }

    private var strengthLabel: String {
        switch score {
        case 0..<25: "Anecdotal"
        case 25..<50: "Emerging"
        case 50..<75: "Supported"
        case 75..<90: "Strong Evidence"
        default: "Clinical Grade"
        }
    }

    private var strengthColor: Color {
        switch score {
        case 0..<25: PBColors.warningAmber
        case 25..<50: PBColors.neonCyan
        case 50..<75: PBColors.electricBlue
        case 75..<90: PBColors.bioGreen
        default: PBColors.bioGreen
        }
    }

    private var gradientColors: [Color] {
        switch score {
        case 0..<25: [PBColors.warningAmber, PBColors.warningAmber.opacity(0.6)]
        case 25..<50: [PBColors.neonCyan, PBColors.electricBlue]
        case 50..<75: [PBColors.electricBlue, PBColors.neonCyan]
        default: [PBColors.electricBlue, PBColors.bioGreen]
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        EvidenceMeterView(score: 15)
        EvidenceMeterView(score: 40)
        EvidenceMeterView(score: 65)
        EvidenceMeterView(score: 85)
        EvidenceMeterView(score: 95)
    }
    .padding()
    .background(PBColors.deepSpaceNavy)
    .preferredColorScheme(.dark)
}
