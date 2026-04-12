import SwiftUI

struct SecretLabView: View {
    @State private var showGlow = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    // Secret Lab Header
                    VStack(spacing: PBSpacing.md) {
                        Image(systemName: "flask.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(PBColors.moltenGold)
                            .shadow(color: PBColors.moltenGold.opacity(showGlow ? 0.6 : 0.2), radius: showGlow ? 20 : 8)
                            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: showGlow)
                            .onAppear { showGlow = true }

                        Text("Secret Research Lab")
                            .font(PBFont.heroTitle)
                            .foregroundStyle(PBColors.moltenGold)

                        Text("Classified peptide intelligence.\nWhat's coming next will change everything.")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, PBSpacing.xl)

                    // Sections
                    VStack(spacing: PBSpacing.md) {
                        SecretLabSection(
                            icon: "eye.slash.fill",
                            title: "Coming Next",
                            subtitle: "Peptides in development & clinical trials",
                            count: 8
                        )

                        SecretLabSection(
                            icon: "arrow.up.circle.fill",
                            title: "Next-Gen Upgrades",
                            subtitle: "The successors to today's top peptides",
                            count: 5
                        )

                        SecretLabSection(
                            icon: "testtube.2",
                            title: "Experimental Stacks",
                            subtitle: "Combination research being studied",
                            count: 12
                        )

                        SecretLabSection(
                            icon: "newspaper.fill",
                            title: "Weekly Intel Drops",
                            subtitle: "Latest findings & conference highlights",
                            count: 3
                        )
                    }
                    .padding(.horizontal)

                    // Unlock CTA
                    VStack(spacing: PBSpacing.md) {
                        Text("Unlock full access to the Secret Lab")
                            .font(PBFont.labelMedium)
                            .foregroundStyle(PBColors.textSecondary)

                        Button {
                            // Show paywall
                        } label: {
                            HStack {
                                Image(systemName: "lock.open.fill")
                                Text("Get Bible Pass")
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PBGoldButtonStyle())
                        .padding(.horizontal)
                    }
                    .padding(.vertical, PBSpacing.lg)

                    Spacer(minLength: PBSpacing.xxl)
                }
            }
            .background(PBColors.deepSpaceNavy)
            .navigationTitle("Secret Lab")
        }
    }
}

// MARK: - Secret Lab Section Card

struct SecretLabSection: View {
    let icon: String
    let title: String
    let subtitle: String
    let count: Int

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(PBColors.moltenGold)
                .frame(width: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
                Text(subtitle)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }

            Spacer()

            HStack(spacing: 4) {
                Text("\(count)")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.moltenGold)
                Image(systemName: "lock.fill")
                    .font(.caption)
                    .foregroundStyle(PBColors.textMuted)
            }
        }
        .pbCard(isPremium: true)
    }
}

#Preview {
    SecretLabView()
        .preferredColorScheme(.dark)
}
