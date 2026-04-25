import SwiftUI

// MARK: - Legacy Journey helpers
// Extracted from JourneyHomeView.swift.bak so consumers (MyStackView,
// DoseLogView, etc.) continue to compile while those screens migrate.

struct EmptyStackCard: View {
    var actionTitle: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: PBSpacing.md) {
            Image(systemName: "square.stack.3d.up.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(PBColors.journeyEmerald)
                .padding(18)
                .background(PBColors.journeyEmerald.opacity(0.14))
                .clipShape(Circle())

            Text(JourneyScreenCopy.emptyStateTitle)
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)

            Text(JourneyScreenCopy.emptyStateDetail)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let onAction {
                Button(action: onAction) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text(actionTitle)
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
                .padding(.top, PBSpacing.xs)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: PBRadius.xl))
        .onTapGesture { onAction?() }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PBSpacing.xl)
        .pbCard(accent: PBColors.journeyEmerald)
    }
}
