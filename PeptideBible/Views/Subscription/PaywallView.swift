import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPlan: Plan = .yearly

    enum Plan { case monthly, yearly }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.xl) {
                    // Header
                    VStack(spacing: PBSpacing.md) {
                        Image(systemName: "book.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(PBColors.moltenGold)

                        Text("Bible Pass")
                            .font(PBFont.heroTitle)
                            .foregroundStyle(PBColors.moltenGold)

                        Text("Unlock the complete Peptide Bible")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                    }
                    .padding(.top, PBSpacing.xl)

                    // Features
                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        FeatureRow(icon: "book.fill", text: "30+ detailed peptide profiles")
                        FeatureRow(icon: "flask.fill", text: "Secret Research Lab access")
                        FeatureRow(icon: "magnifyingglass", text: "Unlimited goal search")
                        FeatureRow(icon: "heart.text.clipboard.fill", text: "Full journey tracking")
                        FeatureRow(icon: "bell.badge.fill", text: "Priority notifications")
                        FeatureRow(icon: "newspaper.fill", text: "Weekly intel drops")
                    }
                    .padding(.horizontal, PBSpacing.xl)

                    // Plan selection
                    VStack(spacing: PBSpacing.md) {
                        PlanCard(
                            title: "Yearly",
                            price: "$39.99/yr",
                            perMonth: "$3.33/mo",
                            badge: "Save 52%",
                            isSelected: selectedPlan == .yearly
                        ) { selectedPlan = .yearly }

                        PlanCard(
                            title: "Monthly",
                            price: "$6.99/mo",
                            perMonth: nil,
                            badge: nil,
                            isSelected: selectedPlan == .monthly
                        ) { selectedPlan = .monthly }
                    }
                    .padding(.horizontal)

                    // Subscribe button
                    Button {
                        // Purchase
                    } label: {
                        Text("Subscribe Now")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBGoldButtonStyle())
                    .padding(.horizontal)

                    // Legal
                    Text("Cancel anytime. Recurring billing. Terms apply.")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textMuted)
                        .multilineTextAlignment(.center)

                    Button("Restore Purchases") { }
                        .font(PBFont.labelSmall)
                        .foregroundStyle(PBColors.textMuted)
                }
            }
            .background(PBColors.deepSpaceNavy)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(PBColors.textMuted)
                    }
                }
            }
        }
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(PBColors.moltenGold)
                .frame(width: 24)
            Text(text)
                .font(PBFont.bodyMedium)
                .foregroundStyle(PBColors.textPrimary)
        }
    }
}

struct PlanCard: View {
    let title: String
    let price: String
    let perMonth: String?
    let badge: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: PBSpacing.sm) {
                        Text(title)
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)
                        if let badge {
                            Text(badge)
                                .font(PBFont.labelMicro)
                                .foregroundStyle(PBColors.deepSpaceNavy)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(PBColors.bioGreen)
                                .clipShape(Capsule())
                        }
                    }
                    if let perMonth {
                        Text(perMonth)
                            .font(PBFont.bodySmall)
                            .foregroundStyle(PBColors.textSecondary)
                    }
                }

                Spacer()

                Text(price)
                    .font(PBFont.labelLarge)
                    .foregroundStyle(isSelected ? PBColors.moltenGold : PBColors.textSecondary)

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? PBColors.moltenGold : PBColors.textMuted)
            }
            .padding(PBSpacing.md)
            .background(PBColors.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.lg)
                    .stroke(isSelected ? PBColors.moltenGold : .clear, lineWidth: 2)
            )
        }
    }
}
