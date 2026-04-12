import SwiftUI

struct WelcomeView: View {
    @State private var showTitle = false
    @State private var showSubtitle = false
    @State private var moleculeRotation: Double = 0

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            // Molecule animation
            ZStack {
                // Orbiting particles
                ForEach(0..<6, id: \.self) { i in
                    Circle()
                        .fill(PBColors.electricBlue.opacity(0.6))
                        .frame(width: 8, height: 8)
                        .offset(x: 60 * cos(Double(i) * .pi / 3 + moleculeRotation),
                                y: 60 * sin(Double(i) * .pi / 3 + moleculeRotation))
                }

                // Center glow
                Circle()
                    .fill(PBColors.electricBlue)
                    .frame(width: 20, height: 20)
                    .shadow(color: PBColors.electricBlue.opacity(0.6), radius: 20)

                // Book icon
                Image(systemName: "book.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(PBColors.textPrimary)
            }
            .frame(width: 160, height: 160)
            .onAppear {
                withAnimation(.linear(duration: 8).repeatForever(autoreverses: false)) {
                    moleculeRotation = .pi * 2
                }
            }

            VStack(spacing: PBSpacing.md) {
                Text("The Peptide Bible")
                    .font(PBFont.heroTitle)
                    .foregroundStyle(PBColors.textPrimary)
                    .opacity(showTitle ? 1 : 0)
                    .offset(y: showTitle ? 0 : 20)

                Text("Everything you need to know.\nAll in one place.")
                    .font(PBFont.bodyLarge)
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .opacity(showSubtitle ? 1 : 0)
                    .offset(y: showSubtitle ? 0 : 15)
            }

            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.3)) { showTitle = true }
            withAnimation(.easeOut(duration: 0.6).delay(0.6)) { showSubtitle = true }
        }
    }
}

#Preview {
    WelcomeView()
        .background(PBColors.deepSpaceNavy)
}
