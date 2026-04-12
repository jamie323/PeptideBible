import SwiftUI

struct GetStartedView: View {
    let onComplete: () -> Void
    @State private var showContent = false

    var body: some View {
        VStack(spacing: PBSpacing.xl) {
            Spacer()

            VStack(spacing: PBSpacing.lg) {
                // Free peptides preview
                VStack(spacing: PBSpacing.sm) {
                    Text("3 Peptides Unlocked Free")
                        .font(PBFont.screenTitle)
                        .foregroundStyle(PBColors.textPrimary)

                    Text("Start exploring right now")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                }

                VStack(spacing: PBSpacing.sm) {
                    FreePeptideRow(name: "BPC-157", category: "Recovery & Healing", icon: "bandage.fill")
                    FreePeptideRow(name: "GHK-Cu", category: "Anti-Aging & Skin", icon: "sparkles")
                    FreePeptideRow(name: "Semaglutide", category: "Weight Loss", icon: "flame.fill")
                }
                .padding(.horizontal)

                // Bible Pass upsell
                VStack(spacing: PBSpacing.md) {
                    Text("Want everything?")
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.moltenGold)

                    Text("Bible Pass: 30+ peptides, Secret Lab, unlimited goals, dose tracking, and more")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textSecondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: PBSpacing.lg) {
                        VStack {
                            Text("$6.99")
                                .font(PBFont.statSmall)
                                .foregroundStyle(PBColors.textPrimary)
                            Text("/month")
                                .font(PBFont.labelMicro)
                                .foregroundStyle(PBColors.textMuted)
                        }

                        VStack {
                            Text("$39.99")
                                .font(PBFont.statSmall)
                                .foregroundStyle(PBColors.moltenGold)
                            Text("/year")
                                .font(PBFont.labelMicro)
                                .foregroundStyle(PBColors.textMuted)
                            Text("Save 52%")
                                .font(PBFont.labelMicro)
                                .foregroundStyle(PBColors.bioGreen)
                        }
                    }
                }
                .padding()
                .background(PBColors.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.lg)
                        .stroke(PBColors.moltenGold.opacity(0.3), lineWidth: 1)
                )
                .padding(.horizontal)
            }

            Spacer()

            VStack(spacing: PBSpacing.md) {
                Button {
                    onComplete()
                } label: {
                    Text("Start Exploring Free")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBPrimaryButtonStyle())

                Button {
                    // Show paywall
                    onComplete()
                } label: {
                    Text("Get Bible Pass")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBGoldButtonStyle())
            }
            .padding(.horizontal, PBSpacing.xl)
            .padding(.bottom)
        }
    }
}

struct FreePeptideRow: View {
    let name: String
    let category: String
    let icon: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(PBColors.electricBlue)
                .frame(width: 30)

            VStack(alignment: .leading) {
                Text(name)
                    .font(PBFont.labelMedium)
                    .foregroundStyle(PBColors.textPrimary)
                Text(category)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
            }

            Spacer()

            Image(systemName: "lock.open.fill")
                .foregroundStyle(PBColors.bioGreen)
        }
        .pbCard()
    }
}
