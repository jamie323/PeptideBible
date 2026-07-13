import SwiftUI

struct EvidenceMeterView: View {
    let score: Int // 1-100
    var showLabel: Bool = true

    @State private var animatedScore: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: PB.Space.s1) {
            if showLabel {
                HStack {
                    Text("Evidence Score")
                        .font(PBType.micro)
                        .foregroundStyle(PB.Text.secondary)
                    Spacer()
                    Text(strengthLabel)
                        .font(PBType.micro)
                        .foregroundStyle(strengthColor)
                }
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(PB.Section.cardDarkElevated)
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
        case 0..<25: PB.Semantic.warn
        case 25..<50: PB.Section.neonCyan
        case 50..<75: PB.Section.electricBlue
        case 75..<90: PB.Semantic.ok
        default: PB.Semantic.ok
        }
    }

    private var gradientColors: [Color] {
        switch score {
        case 0..<25: [PB.Semantic.warn, PB.Semantic.warn.opacity(0.6)]
        case 25..<50: [PB.Section.neonCyan, PB.Section.electricBlue]
        case 50..<75: [PB.Section.electricBlue, PB.Section.neonCyan]
        default: [PB.Section.electricBlue, PB.Semantic.ok]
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
    .background(PB.Section.deepSpaceNavy)
    .preferredColorScheme(.dark)
}
