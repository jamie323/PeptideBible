import SwiftUI

// MARK: - Legacy Journey helpers
// Extracted from the original Journey screen so consumers (MyStackView,
// DoseLogView, etc.) continue to compile while those screens migrate.

struct EmptyStackCard: View {
    var actionTitle: String? = nil
    var onAction: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: PB.Space.s3) {
            Image(systemName: "square.stack.3d.up.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .padding(16)
                .background(PB.Accent.bg)
                .clipShape(Circle())

            Text(JourneyScreenCopy.emptyStateTitle)
                .font(PBType.sans(20, weight: .semibold))
                .foregroundColor(PB.Text.primary)

            Text(JourneyScreenCopy.emptyStateDetail)
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .multilineTextAlignment(.center)

            if let actionTitle, let onAction {
                Button(action: onAction) {
                    HStack(spacing: 8) {
                        Image(systemName: "plus.circle.fill")
                        Text(actionTitle)
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBSolidButtonStyle(tone: .accent))
                .padding(.top, PB.Space.s1)
            }
        }
        .contentShape(RoundedRectangle(cornerRadius: PB.Radius.xl))
        .onTapGesture { onAction?() }
        .frame(maxWidth: .infinity)
        .padding(PB.Space.s5)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Accent.a500.opacity(0.24), lineWidth: 1))
        )
    }
}
