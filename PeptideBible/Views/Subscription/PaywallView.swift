import StoreKit
import SwiftUI

// MARK: - PaywallView (redesign v1)
// Implements `design-handoff/.../Phase 2 - Paywall.html` / `Paywall.jsx`.
// Pre-redesign layout preserved in `PaywallView.swift.bak`.
//
// Real pricing comes from SubscriptionService. Lifetime appears only when the
// App Store product is configured, preventing dead purchase options.

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptionService = SubscriptionService.shared
    @State private var selectedPlan: SubscriptionService.SubscriptionPlan = .yearly
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var errorMessage: String?
    @State private var legalDocument: LegalDocument?

    private let features: [(icon: String, label: String)] = [
        ("books.vertical.fill", "Full Profiles"),
        ("flask.fill", "Secret Lab"),
        ("sparkles", "Frontier Briefs"),
        ("target", "Goal Matches")
    ]

    private let freeIncludes: [String] = [
        "3 starter peptides",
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
        .sheet(item: $legalDocument) { document in
            LegalDocumentView(document: document)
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
                biblePassCard
                planSelector
                unlockGrid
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
        VStack(spacing: 10) {
            Text("BIBLE PASS")
                .font(PBType.mono(12, weight: .heavy))
                .tracking(2.2)
                .foregroundColor(PB.Gold.g500)
                .padding(.horizontal, 14)
                .frame(height: 32)
                .background(
                    Capsule()
                        .fill(PB.Gold.bg)
                        .overlay(Capsule().stroke(PB.Gold.g500.opacity(0.42), lineWidth: 1))
                )

            Text("Unlock the hidden dex.")
                .font(PBType.sans(35, weight: .heavy))
                .tracking(-0.7)
                .foregroundColor(PB.Text.primary)
                .multilineTextAlignment(.center)

            Text("Full profiles. Secret Lab. Frontier drops.")
                .font(PBType.sans(17, weight: .semibold))
                .foregroundColor(PB.Text.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
        .padding(.top, 18)
    }

    // MARK: - Bible pass

    private var biblePassCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [PB.Gold.g500.opacity(0.24), PB.Accent.a700.opacity(0.16), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .stroke(PB.Gold.g500.opacity(0.45), lineWidth: 1.4)
                )
                .shadow(color: PB.Gold.g500.opacity(0.18), radius: 24, y: 12)

            HStack(spacing: PB.Space.s3) {
                passOrb
                VStack(alignment: .leading, spacing: 8) {
                    Text("PRO DEX")
                        .font(PBType.mono(10, weight: .heavy))
                        .tracking(1.4)
                        .foregroundColor(PB.Gold.g500)
                    Text("\(PeptideCatalog.shippedCount) entries")
                        .font(PBType.sans(28, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                    HStack(spacing: 7) {
                        miniProof("34 curated")
                        miniProof("weekly drops")
                    }
                }
                Spacer()
            }
            .padding(PB.Space.s4)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private var passOrb: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [PB.Gold.g500, PB.Accent.a500.opacity(0.8), PB.Surface.bg0], center: .topLeading, startRadius: 4, endRadius: 82))
            Circle().stroke(Color.white.opacity(0.18), lineWidth: 1)
            Image(systemName: "books.vertical.fill")
                .font(.system(size: 36, weight: .heavy))
                .foregroundColor(PB.Text.primary)
        }
        .frame(width: 86, height: 86)
        .shadow(color: PB.Gold.g500.opacity(0.26), radius: 18)
    }

    private func miniProof(_ text: String) -> some View {
        Text(text)
            .font(PBType.sans(12, weight: .heavy))
            .foregroundColor(PB.Text.primary)
            .padding(.horizontal, 9)
            .frame(height: 28)
            .background(Capsule().fill(Color.white.opacity(0.08)))
    }

    // MARK: - Legacy proof tile

    private func proofTile(number: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(number).font(PBType.mono(16, weight: .semibold)).tracking(-0.2).foregroundColor(PB.Text.primary)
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
            Text("Choose plan")
                .font(PBType.sans(20, weight: .heavy))
                .foregroundColor(PB.Text.primary)
                .padding(.horizontal, 4)

            VStack(spacing: 6) {
                planRow(plan: .yearly, displayName: "Annual", badge: "BEST VALUE",
                        fallbackPrice: "$39.99", fallbackSub: "per year",
                        note: "$3.33/mo · save 52%")
                planRow(plan: .monthly, displayName: "Monthly", badge: nil,
                        fallbackPrice: "$6.99", fallbackSub: "per month",
                        note: "Cancel anytime")
                if subscriptionService.product(for: .lifetime) != nil {
                    planRow(plan: .lifetime, displayName: "Lifetime", badge: "ONE-TIME",
                            fallbackPrice: "$79.00", fallbackSub: "forever",
                            note: "Pay once")
                }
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
                    Text(note)
                        .font(PBType.sans(13, weight: .semibold))
                        .foregroundColor(PB.Text.secondary)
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
            .padding(.vertical, 15)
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

    // MARK: - Unlock grid

    private var unlockGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("What unlocks")
                .font(PBType.sans(20, weight: .heavy))
                .foregroundColor(PB.Text.primary)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(Array(features.enumerated()), id: \.offset) { _, f in
                    unlockTile(icon: f.icon, label: f.label)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 18)
    }

    private func unlockTile(icon: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24, weight: .heavy))
                .foregroundColor(PB.Gold.g500)
                .frame(width: 48, height: 48)
                .background(Circle().fill(PB.Gold.bg))
            Text(label)
                .font(PBType.sans(15, weight: .heavy))
                .foregroundColor(PB.Text.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 104)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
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
                Text("Research workflow")
                    .font(PBType.micro)
                    .tracking(1.2)
                    .foregroundColor(PB.Text.tertiary)
                    .padding(.leading, 4)
            }
            Text("\"Built for quick discovery: evidence status, frontier signals, and source packets in one place.\"")
                .font(PBType.body.italic())
                .foregroundColor(PB.Text.secondary)
                .lineSpacing(2)
            Text("— Peptide Bible editorial note").pbMicro()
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
                Button("Terms") { legalDocument = .terms }
                Button("Privacy") { legalDocument = .privacy }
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
            Button { Task { await handlePrimaryCTA() } } label: {
                HStack {
                    if isPurchasing || (subscriptionService.product(for: selectedPlan) == nil && isRestoring) {
                        ProgressView().tint(PB.Surface.bg0)
                    } else {
                        Text(ctaTitle)
                    }
                }
            }
            .buttonStyle(PBSolidButtonStyle(tone: .accent))
            .disabled(isPurchasing || isRestoring)
            .opacity(subscriptionService.product(for: selectedPlan) == nil ? 0.78 : 1)

            Text(ctaFinePrint)
                .font(PBType.sans(12, weight: .semibold))
                .foregroundColor(PB.Text.tertiary)
                .multilineTextAlignment(.center)
        }
    }

    private var ctaFinePrint: String {
        if subscriptionService.product(for: selectedPlan) == nil {
            return "Live pricing loads from the App Store. Tap to retry if it stalls."
        }
        return "App Store billing. Cancel anytime."
    }

    private var ctaTitle: String {
        let state = PaywallCTAState.make(
            selectedPlan: selectedPlan,
            hasProduct: subscriptionService.product(for: selectedPlan) != nil,
            hasIntroOffer: subscriptionService.product(for: selectedPlan)?.subscription?.introductoryOffer != nil,
            isPurchasing: isPurchasing,
            isRestoring: isRestoring
        )
        return state.title
    }

    // MARK: - Actions

    private func handlePrimaryCTA() async {
        guard subscriptionService.product(for: selectedPlan) != nil else {
            await retryLoadProducts()
            return
        }

        await purchaseSelectedPlan()
    }

    private func retryLoadProducts() async {
        isRestoring = true
        errorMessage = nil
        defer { isRestoring = false }

        await subscriptionService.loadProducts()

        if subscriptionService.product(for: selectedPlan) == nil {
            errorMessage = "App Store pricing is still unavailable for this product ID. Check App Store Connect and sandbox availability."
        }
    }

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
            errorMessage = PaywallPurchaseErrorMessage.make(from: error.localizedDescription)
        }
    }

    private func restorePurchases() async {
        isRestoring = true
        errorMessage = nil
        defer { isRestoring = false }
        await subscriptionService.restorePurchases()
    }
}

enum LegalDocument: Identifiable {
    case terms
    case privacy

    var id: String { title }

    var title: String {
        switch self {
        case .terms: "Terms"
        case .privacy: "Privacy"
        }
    }

    var body: String {
        switch self {
        case .terms:
            """
            Peptide Bible is an educational research reference and tracking tool. Content is not medical advice, diagnosis, or treatment.

            Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Manage or cancel subscriptions in your Apple ID settings.

            Peptide information, dosage ranges, and frontier research notes must be reviewed with a qualified clinician before any real-world decision.
            """
        case .privacy:
            """
            Peptide Bible stores your onboarding choices, stack entries, dose logs, and reminder preferences on device to power the tracker experience.

            Purchase status is processed through Apple and RevenueCat. We do not sell personal health information.

            If cloud sync or account features are added later, this policy should be updated before release.
            """
        }
    }
}

struct LegalDocumentView: View {
    let document: LegalDocument
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(document.body)
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
            }
            .background(PB.Surface.bg1)
            .navigationTitle(document.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
