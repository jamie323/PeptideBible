import SwiftUI

struct WelcomeView: View {
    @State private var showBook = false
    @State private var showTitle = false
    @State private var showTagline = false
    @State private var showBadges = false
    @State private var titleShimmer = false

    var body: some View {
        ZStack {
            HeroBackgroundView(imageAsset: "HeroWelcome")
            LinearGradient(
                colors: [
                    PBColors.deepSpaceNavy.opacity(0.1),
                    PBColors.deepSpaceNavy.opacity(0.45),
                    PBColors.deepSpaceNavy.opacity(0.92)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            VStack(spacing: PBSpacing.xl) {
                Spacer(minLength: PBSpacing.xxl)

                // Glowing emblem
                ZStack {
                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [
                                    PBColors.bibleMagenta,
                                    PBColors.electricBlue,
                                    PBColors.neonCyan,
                                    PBColors.moltenGold,
                                    PBColors.bibleMagenta
                                ],
                                center: .center
                            ),
                            lineWidth: 3
                        )
                        .frame(width: 180, height: 180)
                        .rotationEffect(.degrees(titleShimmer ? 360 : 0))
                        .animation(.linear(duration: 14).repeatForever(autoreverses: false), value: titleShimmer)

                    Circle()
                        .fill(PBColors.deepSpaceNavy.opacity(0.6))
                        .frame(width: 160, height: 160)
                        .overlay(
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [PBColors.electricBlue.opacity(0.4), .clear],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 80
                                    )
                                )
                        )

                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 72, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [PBColors.moltenGold, PBColors.goldShimmer],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: PBColors.moltenGold.opacity(0.8), radius: 24)
                }
                .scaleEffect(showBook ? 1 : 0.4)
                .opacity(showBook ? 1 : 0)

                VStack(spacing: PBSpacing.md) {
                    VStack(spacing: PBSpacing.md) {
                        Text("THE")
                            .font(PBFont.rounded(28, weight: .heavy))
                            .tracking(8)
                            .foregroundStyle(PBColors.moltenGold)
                            .opacity(showTitle ? 1 : 0)

                        Text("Peptide Bible")
                            .font(.system(size: 52, weight: .heavy, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color.white,
                                        PBColors.neonCyan,
                                        Color.white,
                                        PBColors.neonCyan
                                    ],
                                    startPoint: titleShimmer ? .leading : .trailing,
                                    endPoint: titleShimmer ? .trailing : .leading
                                )
                            )
                            .shadow(color: PBColors.electricBlue.opacity(0.7), radius: 16)
                            .shadow(color: .black.opacity(0.6), radius: 8, y: 4)
                            .multilineTextAlignment(.center)
                            .opacity(showTitle ? 1 : 0)
                            .scaleEffect(showTitle ? 1 : 0.7)

                        Text("Learn the basics. Track your routine. Watch the frontier.")
                            .font(PBFont.bodySmall)
                            .foregroundStyle(PBColors.textSecondary.opacity(0.92))
                            .multilineTextAlignment(.center)
                            .padding(.top, PBSpacing.xs)
                            .opacity(showTagline ? 1 : 0)
                    }

                    FlowRow(spacing: PBSpacing.sm) {
                        BadgePill(icon: "book.fill", text: "Learn", color: PBColors.bibleViolet)
                        BadgePill(icon: "heart.text.clipboard.fill", text: "Track", color: PBColors.journeyEmerald)
                        BadgePill(icon: "flask.fill", text: "Watch", color: PBColors.moltenGold)
                    }
                    .opacity(showBadges ? 1 : 0)
                    .offset(y: showBadges ? 0 : 20)
                }
                .padding(.horizontal, PBSpacing.lg)
                .padding(.vertical, PBSpacing.lg)
                .background(PBColors.deepSpaceNavy.opacity(0.45))
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.xl)
                        .stroke(Color.white.opacity(0.08), lineWidth: 1)
                )
                .padding(.horizontal, PBSpacing.md)

                Spacer()
            }
            .padding(.horizontal, PBSpacing.md)
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1)) { showBook = true }
            withAnimation(.spring(response: 0.8, dampingFraction: 0.75).delay(0.5)) { showTitle = true }
            withAnimation(.easeOut(duration: 0.6).delay(1.0)) { showTagline = true }
            withAnimation(.easeOut(duration: 0.6).delay(1.3)) { showBadges = true }
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) { titleShimmer = true }
        }
    }
}

struct BadgePill: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: PBSpacing.xs) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .bold))
            Text(text)
                .font(PBFont.rounded(14, weight: .semibold))
        }
        .foregroundStyle(Color.white)
        .padding(.horizontal, PBSpacing.md)
        .padding(.vertical, PBSpacing.sm)
        .background(color.opacity(0.85))
        .clipShape(Capsule())
        .overlay(
            Capsule().stroke(Color.white.opacity(0.3), lineWidth: 1)
        )
        .shadow(color: color.opacity(0.5), radius: 10)
    }
}

#Preview {
    WelcomeView()
}
