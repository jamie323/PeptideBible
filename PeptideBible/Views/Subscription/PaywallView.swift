import StoreKit
import SwiftUI

// MARK: - PaywallView (redesign v1)
// Implements `design-handoff/.../Phase 2 - Paywall.html` / `Paywall.jsx`.
// Pre-redesign layout preserved in `PaywallView.swift.bak`.
//
// Real pricing comes from SubscriptionService (monthly / yearly). The
// "Lifetime" tile from the mockup is intentionally omitted until the
// store offers a non-consumable lifetime SKU.

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptionService = SubscriptionService.shared
    @State private var selectedPlan: SubscriptionService.SubscriptionPlan = .yearly
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var errorMessage: String?

    private let features: [(icon: String, label: String, note: String)] = [
        ("books.vertical", "All peptide monographs", "Full evidence + dosing + sourcing"),
        ("flask", "Unlimited stack builder", "Interaction + synergy scoring"),
        ("target", "Protocol tracking", "Unlimited active protocols"),
        ("bolt", "New research alerts", "Only for peptides you follow"),
        ("square.and.arrow.up.on.square", "Export to clinician", "PDF report for your doctor")
    ]

    private let freeIncludes: [String] = [
        "First 20 peptides",
        "Basic evidence summary",
        "1 protocol tracker"
    ]

    var body: some View {
        ZStack {
            PB.Surface.bg1.ignoresSafeArea()
            accentWash
            scrollContent
            PBStickyBottomCTA { ctaContent }
        }
        .task {
            if subscriptionService.products.isEmpty {
                await subscriptionService.loadProducts()
            }
        }
    }

    // MARK: - Accent wash

    private var accentWash: some View {
        RadialGradient(
            colors: [PB.Accent.a500.opacity(0.18), .clear],
            center: .top,
            startRadius: 0,
            endRadius: 320
        )
        .frame(height: 320)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    // MARK: - Scroll content

    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                header
                hero
                proofRow
                planSelector
                featuresCard
                freeIncludesStrip
                testimonial
                footerLinks
                Color.clear.frame(height: 140)
            }
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("PEPTIDE BIBLE · PRO").pbEyebrow(color: PB.Text.tertiary)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .frame(width: 32, height: 32)
                    .background(
                        Circle()
                            .fill(PB.Surface.bg3)
                            .overlay(Circle().stroke(PB.Hairline.regular, lineWidth: 1))
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 56)
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 11, weight: .semibold))
                Text("UNLOCK BIBLE").font(PBType.mono(10, weight: .semibold)).tracking(1.2)
            }
            .foregroundColor(PB.Accent.a300)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(PB.Accent.bg)
                    .overlay(Capsule().stroke(PB.Accent.a500.opacity(0.35), lineWidth: 1))
            )
            .padding(.bottom, 16)

            Text("The full library,\nfor the price of one bottle.")
                .font(PBType.sans(26, weight: .semibold))
                .tracking(-0.7)
                .foregroundColor(PB.Text.primary)
                .multilineTextAlignment(.center)
                .lineSpacing(1)

            Text("247 monographs · 1,400+ cited studies · new data weekly.")
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 320)
                .padding(.top, 6)
        }
        .padding(.horizontal, 24)
        .padding(.top, 20)
    }

    // MARK: - Proof row

    private var proofRow: some View {
        HStack(spacing: 6) {
            proofTile(number: "247", label: "Peptides")
            proofTile(number: "1.4k+", label: "Studies")
            proofTile(number: "12", label: "Updates / mo")
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private func proofTile(number: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(number)
                .font(PBType.mono(16, weight: .semibold))
                .tracking(-0.2)
                .foregroundColor(PB.Text.primary)
            Text(label).pbMicro()
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    // MARK: - Plan selector

    private var planSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("— CHOOSE PLAN").pbMicro().padding(.horizontal, 8)

            VStack(spacing: 6) {
                planRow(plan: .yearly, displayName: "Annual", badge: "BEST VALUE",
                        fallbackPrice: "$89", fallbackSub: "per year",
                        note: "$7.42/mo · save 38%")
                planRow(plan: .monthly, displayName: "Monthly", badge: nil,
                        fallbackPrice: "$12", fallbackSub: "per month",
                        note: "Cancel anytime")
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 18)
    }

    private func planRow(
        plan: SubscriptionService.SubscriptionPlan,
        displayName: String,
        badge: String?,
        fallbackPrice: String,
        fallbackSub: String,
        note: String
    ) -> some View {
        let isOn = selectedPlan == plan
        let product = subscriptionService.product(for: plan)
        return Button { selectedPlan = plan } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .stroke(isOn ? PB.Accent.a500 : PB.Hairline.stronger, lineWidth: 2)
                        .frame(width: 18, height: 18)
                    if isOn {
                        Circle().fill(PB.Accent.a500).frame(width: 18, height: 18)
                        Circle().fill(PB.Surface.bg0).frame(width: 6, height: 6)
                    }
                }
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(displayName)
                            .font(PBType.sans(13, weight: .semibold))
                            .foregroundColor(PB.Text.primary)
                        if let badge {
                            Text(badge)
                                .font(PBType.mono(9, weight: .heavy))
                                .tracking(1.0)
                                .foregroundColor(PB.Semantic.ok)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(
                                    RoundedRectangle(cornerRadius: PB.Radius.xs)
                                        .fill(PB.Semantic.okBg)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: PB.Radius.xs)
                                                .stroke(PB.Semantic.ok.opacity(0.35), lineWidth: 1)
                                        )
                                )
                        }
                    }
                    Text(note).pbMicro()
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text(product?.displayPrice ?? fallbackPrice)
                        .font(PBType.mono(16, weight: .semibold))
                        .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.primary)
                        .tracking(-0.2)
                    Text(fallbackSub).pbMicro()
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(isOn ? PB.Accent.bg : PB.Surface.bg3)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .stroke(isOn ? PB.Accent.a500 : PB.Hairline.regular, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Features

    private var featuresCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("— WHAT YOU UNLOCK").pbMicro()

            VStack(spacing: 1) {
                ForEach(Array(features.enumerated()), id: \.offset) { _, f in
                    featureRow(icon: f.icon, label: f.label, note: f.note)
                }
            }
            .background(PB.Hairline.regular)
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.md))
            .overlay(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .stroke(PB.Hairline.regular, lineWidth: 1)
            )
        }
        .padding(.horizontal, 24)
        .padding(.top, 18)
    }

    private func featureRow(icon: String, label: String, note: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.sm)
                        .fill(PB.Accent.a500.opacity(0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: PB.Radius.sm)
                                .stroke(PB.Accent.a500.opacity(0.28), lineWidth: 1)
                        )
                )
            VStack(alignment: .leading, spacing: 1) {
                Text(label).font(PBType.sans(13, weight: .semibold)).foregroundColor(PB.Text.primary)
                Text(note).pbMicro()
            }
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 11, weight: .heavy))
                .foregroundColor(PB.Semantic.ok)
        }
        .padding(.horizontal, 12).padding(.vertical, 11)
        .background(PB.Surface.bg3)
    }

    // MARK: - Free includes strip

    private var freeIncludesStrip: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Free plan includes").pbMicro()
            Text(freeIncludes.joined(separator: " · "))
                .font(PBType.sans(11.5))
                .foregroundColor(PB.Text.tertiary)
                .lineSpacing(1.5)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .foregroundColor(PB.Hairline.stronger)
        )
        .padding(.horizontal, 24)
        .padding(.top, 10)
    }

    // MARK: - Testimonial

    private var testimonial: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundColor(PB.Accent.a300)
                }
                Text("4.8 · 12.4k reviews")
                    .font(PBType.micro)
                    .tracking(1.2)
                    .foregroundColor(PB.Text.tertiary)
                    .padding(.leading, 4)
            }
            Text("\"Replaced four spreadsheets and a PubMed tab. The evidence meter alone is worth the subscription.\"")
                .font(PBType.body.italic())
                .foregroundColor(PB.Text.secondary)
                .lineSpacing(2)
            Text("— Dr. L. Okafor, sports medicine").pbMicro()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
        .padding(.horizontal, 24)
        .padding(.top, 22)
    }

    // MARK: - Footer links

    private var footerLinks: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                Button("Restore") { Task { await restorePurchases() } }
                Button("Terms") {}
                Button("Privacy") {}
            }
            .font(PBType.sans(11))
            .foregroundColor(PB.Text.tertiary)
            .buttonStyle(.plain)

            Text("Recurring billing. Pro content is research reference, not medical advice.")
                .pbMicro()
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    // MARK: - CTA bar

    private var ctaContent: some View {
        VStack(spacing: 8) {
            if let error = errorMessage {
                Text(error).pbMicro(color: PB.Semantic.err).multilineTextAlignment(.center)
            }
            Button { Task { await purchaseSelectedPlan() } } label: {
                HStack {
                    if isPurchasing {
                        ProgressView().tint(PB.Surface.bg0)
                    } else {
                        Text(ctaTitle)
                    }
                }
            }
            .buttonStyle(PBSolidButtonStyle(tone: .accent))
            .disabled(isPurchasing || isRestoring || subscriptionService.product(for: selectedPlan) == nil)

            Text("No charge today · Reminder 2 days before trial ends").pbMicro()
        }
    }

    private var ctaTitle: String {
        let state = PaywallCTAState.make(
            selectedPlan: selectedPlan,
            hasProduct: subscriptionService.product(for: selectedPlan) != nil,
            isPurchasing: isPurchasing,
            isRestoring: isRestoring
        )
        return state.title
    }

    // MARK: - Actions

    private func purchaseSelectedPlan() async {
        guard let product = subscriptionService.product(for: selectedPlan) else {
            errorMessage = "This plan is not available right now. Please try again in a moment."
            return
        }
        isPurchasing = true
        errorMessage = nil
        defer { isPurchasing = false }
        do {
            let didPurchase = try await subscriptionService.purchase(product)
            if didPurchase { dismiss() }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func restorePurchases() async {
        isRestoring = true
        errorMessage = nil
        defer { isRestoring = false }
        do {
            _ = try await subscriptionService.restorePurchases()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
