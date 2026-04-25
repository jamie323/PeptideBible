import StoreKit
import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptionService = SubscriptionService.shared
    @State private var selectedPlan: SubscriptionService.SubscriptionPlan = .yearly
    @State private var shimmer = false
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var errorMessage: String?
    private let features: [(icon: String, text: String)] = [
        ("books.vertical.fill", "Full curated encyclopedia access across the premium library"),
        ("flask.fill", "Secret Lab watchlists, Intel Drops, and emerging-compound coverage"),
        ("target", "Goal matching with deeper discovery context beyond the free tier"),
        ("heart.text.clipboard.fill", "Dose history, reminders, and daily tracking in one place"),
        ("rectangle.stack.fill", "A smoother stack workflow for building and managing routines"),
        ("bell.badge.fill", "Restore purchases anytime and keep premium access synced")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                PBColors.deepSpaceNavy
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    paywallHeroBackdrop
                    Spacer()
                }

                ScrollView {
                    VStack(spacing: PBSpacing.lg) {
                        headerCard
                        featureCard
                        planCardSection
                        legalSummary
                        Spacer(minLength: 220)
                    }
                    .padding(.horizontal, PBSpacing.lg)
                    .padding(.top, PBSpacing.xl)
                }
                .scrollIndicators(.hidden)
            }
            .safeAreaInset(edge: .bottom) {
                purchaseFooter
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(Color.white.opacity(0.7))
                    }
                }
            }
        }
        .onAppear { shimmer = true }
        .task {
            if subscriptionService.products.isEmpty {
                await subscriptionService.loadProducts()
            }
            await subscriptionService.updateSubscriptionStatus()
        }
    }

    private var selectedProduct: Product? {
        subscriptionService.product(for: selectedPlan)
    }

    private var ctaState: PaywallCTAState {
        PaywallCTAState.make(
            selectedPlan: selectedPlan,
            hasProduct: selectedProduct != nil,
            isPurchasing: isPurchasing,
            isRestoring: isRestoring
        )
    }

    private var isLoadingProducts: Bool {
        selectedProduct == nil && !isPurchasing && !isRestoring
    }

    private var selectedPlanBlurb: String {
        switch selectedPlan {
        case .yearly:
            return "Yearly is the best fit if you want the full library and premium tools with the strongest long-term value."
        case .monthly:
            return "Monthly keeps the upfront commitment lighter while still opening the full premium experience."
        case .free:
            return "Browse the free tier anytime."
        }
    }

    private func planPrice(for plan: SubscriptionService.SubscriptionPlan) -> String {
        subscriptionService.product(for: plan)?.displayPrice ?? fallbackPrice(for: plan)
    }

    private func planSubtitle(for plan: SubscriptionService.SubscriptionPlan) -> String? {
        guard let product = subscriptionService.product(for: plan) else {
            return plan == .yearly ? "Annual access" : "Monthly access"
        }
        return product.subscription.map { subscriptionPeriodDescription(for: $0) }
    }

    private func subscriptionPeriodDescription(for info: Product.SubscriptionInfo) -> String {
        let period = info.subscriptionPeriod
        let value = period.value
        let unit: String = switch period.unit {
        case .day: value == 1 ? "day" : "days"
        case .week: value == 1 ? "week" : "weeks"
        case .month: value == 1 ? "month" : "months"
        case .year: value == 1 ? "year" : "years"
        @unknown default: "billing period"
        }
        return "\(value) \(unit) access"
    }

    private func fallbackPrice(for plan: SubscriptionService.SubscriptionPlan) -> String {
        switch plan {
        case .monthly:
            "Monthly plan"
        case .yearly:
            "Yearly plan"
        case .free:
            "Free"
        }
    }

    private func purchaseSelectedPlan() async {
        guard let product = selectedProduct else {
            errorMessage = "This plan is not available right now. Please try again in a moment."
            return
        }

        isPurchasing = true
        errorMessage = nil
        defer { isPurchasing = false }

        do {
            let didPurchase = try await subscriptionService.purchase(product)
            if didPurchase {
                dismiss()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func restorePurchases() async {
        isRestoring = true
        errorMessage = nil
        defer { isRestoring = false }

        await subscriptionService.restorePurchases()
        if subscriptionService.isSubscribed {
            dismiss()
        } else {
            errorMessage = "No previous subscription was found for this Apple ID."
        }
    }

    private var paywallHeroBackdrop: some View {
        Image("HeroSecretLab")
            .resizable()
            .scaledToFill()
            .frame(height: 280)
            .frame(maxWidth: .infinity)
            .clipped()
            .opacity(0.28)
            .overlay(
                LinearGradient(
                    colors: [
                        PBColors.deepSpaceNavy.opacity(0.12),
                        PBColors.deepSpaceNavy.opacity(0.35),
                        PBColors.deepSpaceNavy.opacity(0.98)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(alignment: .top) {
                HeroBackgroundView(gradient: PBColors.secretLabGradient)
                    .opacity(0.18)
                    .allowsHitTesting(false)
            }
            .mask(
                LinearGradient(
                    colors: [.white, .white, .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .ignoresSafeArea(edges: .top)
    }

    private var headerCard: some View {
        VStack(spacing: PBSpacing.md) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                PBColors.moltenGold.opacity(0.22),
                                PBColors.moltenGold.opacity(0.04),
                                .clear
                            ],
                            center: .center,
                            startRadius: 8,
                            endRadius: 54
                        )
                    )
                    .frame(width: 120, height: 120)
                    .scaleEffect(shimmer ? 1.04 : 0.96)
                    .animation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true), value: shimmer)

                Circle()
                    .fill(PBColors.premiumGradient)
                    .frame(width: 82, height: 82)
                    .shadow(color: PBColors.moltenGold.opacity(0.28), radius: 18)

                Image(systemName: "crown.fill")
                    .font(.system(size: 34, weight: .heavy))
                    .foregroundStyle(PBColors.deepSpaceNavy)
            }

            Text("BIBLE PASS")
                .font(PBFont.rounded(18, weight: .heavy))
                .tracking(6)
                .foregroundStyle(PBColors.moltenGold)

            Text("Unlock Everything")
                .font(PBFont.rounded(38, weight: .heavy))
                .foregroundStyle(PBColors.textPrimary)
                .multilineTextAlignment(.center)

            Text("One membership for the full library, premium research watchlists, and the deeper tracking tools across the app.")
                .font(PBFont.rounded(17, weight: .medium))
                .foregroundStyle(PBColors.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .padding(PBSpacing.xl)
        .background(
            RoundedRectangle(cornerRadius: PBRadius.xxl)
                .fill(PBColors.cardDark.opacity(0.94))
        )
        .overlay(
            RoundedRectangle(cornerRadius: PBRadius.xxl)
                .stroke(PBColors.moltenGold.opacity(0.28), lineWidth: 1.5)
        )
        .pbShadow(.heavy)
    }

    private var featureCard: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            Text("Everything included")
                .font(PBFont.rounded(24, weight: .bold))
                .foregroundStyle(PBColors.textPrimary)

            Text("Bible Pass is positioned as a single upgrade across research, discovery, and tracking.")
                .font(PBFont.rounded(15, weight: .medium))
                .foregroundStyle(PBColors.textMuted)

            ForEach(Array(features.enumerated()), id: \.offset) { _, feature in
                FeatureRow(icon: feature.icon, text: feature.text)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PBSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: PBRadius.xxl)
                .fill(PBColors.cardDarkElevated.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: PBRadius.xxl)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var planCardSection: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            Text("Choose your membership")
                .font(PBFont.rounded(24, weight: .bold))
                .foregroundStyle(PBColors.textPrimary)

            Text(selectedPlanBlurb)
                .font(PBFont.rounded(15, weight: .medium))
                .foregroundStyle(PBColors.textSecondary)

            if isLoadingProducts {
                HStack(spacing: PBSpacing.sm) {
                    ProgressView()
                        .tint(PBColors.moltenGold)
                    Text("Fetching App Store pricing for this device.")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textMuted)
                }
            }

            VStack(spacing: PBSpacing.md) {
                PlanCard(
                    title: "Yearly",
                    price: planPrice(for: .yearly),
                    perMonth: planSubtitle(for: .yearly),
                    badge: "BEST VALUE",
                    isSelected: selectedPlan == .yearly
                ) { selectedPlan = .yearly }

                PlanCard(
                    title: "Monthly",
                    price: planPrice(for: .monthly),
                    perMonth: planSubtitle(for: .monthly),
                    badge: nil,
                    isSelected: selectedPlan == .monthly
                ) { selectedPlan = .monthly }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PBSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: PBRadius.xxl)
                .fill(PBColors.cardDark.opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: PBRadius.xxl)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
    }

    private var purchaseFooter: some View {
        VStack(spacing: PBSpacing.sm) {
            if isLoadingProducts {
                VStack(spacing: 6) {
                    HStack(spacing: PBSpacing.sm) {
                        ProgressView()
                            .tint(PBColors.moltenGold)
                        Text("Connecting to App Store…")
                            .font(PBFont.labelMedium)
                            .foregroundStyle(PBColors.textPrimary)
                    }

                    Text("Live pricing appears shortly.")
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.textMuted)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, PBSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: PBRadius.xl)
                        .fill(PBColors.cardDarkElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.xl)
                        .stroke(PBColors.moltenGold.opacity(0.25), lineWidth: 1)
                )
            } else {
                Button {
                    Task { await purchaseSelectedPlan() }
                } label: {
                    HStack(spacing: PBSpacing.sm) {
                        if isPurchasing || isRestoring {
                            ProgressView()
                                .tint(PBColors.deepSpaceNavy)
                        } else {
                            Image(systemName: "lock.open.fill")
                        }
                        Text(ctaState.title)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBGoldButtonStyle())
                .disabled(ctaState.isDisabled)
 
                Text(ctaState.detail)
                    .font(PBFont.rounded(14, weight: .medium))
                    .foregroundStyle(PBColors.textSecondary)
                    .multilineTextAlignment(.center)
            }

            Button(isRestoring ? "Restoring…" : "Restore Purchases") {
                Task { await restorePurchases() }
            }
            .font(PBFont.labelMedium)
            .foregroundStyle(PBColors.textSecondary)
            .disabled(isPurchasing || isRestoring)

            if let errorMessage {
                Text(errorMessage)
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.errorRed)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, PBSpacing.lg)
        .padding(.top, PBSpacing.sm)
        .padding(.bottom, PBSpacing.sm)
        .background(
            Rectangle()
                .fill(PBColors.deepSpaceNavy.opacity(0.96))
                .overlay(alignment: .top) {
                    Divider()
                        .overlay(Color.white.opacity(0.08))
                }
                .ignoresSafeArea()
        )
    }

    private var legalSummary: some View {
        Text("Billed by Apple. Cancel anytime in App Store subscriptions. Restore purchases whenever you need.")
            .font(PBFont.rounded(13, weight: .medium))
            .foregroundStyle(PBColors.textMuted)
            .multilineTextAlignment(.center)
            .padding(.horizontal, PBSpacing.md)
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            ZStack {
                Circle()
                    .fill(PBColors.moltenGold.opacity(0.14))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(PBColors.moltenGold)
            }
            Text(text)
                .font(PBFont.rounded(16, weight: .medium))
                .foregroundStyle(PBColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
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
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: PBSpacing.sm) {
                        Text(title)
                            .font(PBFont.rounded(20, weight: .bold))
                            .foregroundStyle(PBColors.textPrimary)
                        if let badge {
                            Text(badge)
                                .font(PBFont.labelMicro)
                                .foregroundStyle(PBColors.deepSpaceNavy)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(PBColors.bioGreen)
                                .clipShape(Capsule())
                        }
                    }
                    if let perMonth {
                        Text(perMonth)
                            .font(PBFont.rounded(15, weight: .medium))
                            .foregroundStyle(PBColors.moltenGold)
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text(price)
                        .font(PBFont.rounded(19, weight: .heavy))
                        .foregroundStyle(isSelected ? PBColors.moltenGold : PBColors.textSecondary)

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22))
                        .foregroundStyle(isSelected ? PBColors.moltenGold : PBColors.textMuted)
                }
            }
            .padding(PBSpacing.md + 4)
            .background(isSelected ? PBColors.cardDarkElevated : PBColors.cardDark)
            .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: PBRadius.xl)
                    .stroke(isSelected ? PBColors.moltenGold : Color.white.opacity(0.08), lineWidth: 2)
            )
        }
    }
}
