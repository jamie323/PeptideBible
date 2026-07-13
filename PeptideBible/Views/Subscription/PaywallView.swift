import StoreKit
import SwiftUI

// MARK: - PaywallView (redesign v1)
// Implements `design-handoff/.../Phase 2 - Paywall.html` / `Paywall.jsx`.
// Real pricing comes from SubscriptionService. Lifetime appears only when the
// App Store product is configured, preventing dead purchase options.

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptionService = SubscriptionService.shared
    @State private var selectedPlan: SubscriptionService.SubscriptionPlan = .yearly
    @State private var isPurchasing = false
    @State private var isRestoring = false
    @State private var errorMessage: String?

    private let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
    private let privacyURL = URL(string: "https://peptidebible-support.vercel.app/privacy")!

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
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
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

    // MARK: - Screen content

    private var scrollContent: some View {
        VStack(spacing: 0) {
            header
            hero
            compactProofStrip
            valuePillars
            planSelector
            Spacer(minLength: 0)
            footerLinks
        }
        .padding(.bottom, 154)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("PEPTIDE PASS").pbEyebrow(color: PB.Text.tertiary)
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
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(Rectangle())
            .buttonStyle(.plain)
            .accessibilityLabel("Close Peptide Pass")
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 32)
    }

    // MARK: - Hero

    private var hero: some View {
        VStack(spacing: 8) {
            Text("PEPTIDE PASS")
                .font(PBType.mono(12, weight: .heavy))
                .tracking(2.2)
                .foregroundColor(PB.Gold.g500)
                .padding(.horizontal, 14)
                .frame(height: 30)
                .background(
                    Capsule()
                        .fill(PB.Gold.bg)
                        .overlay(Capsule().stroke(PB.Gold.g500.opacity(0.42), lineWidth: 1))
                )

            Text("Track your protocol. Know what actually works.")
                .font(PBType.sans(30, weight: .heavy, relativeTo: .title))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.8)

            Text("Your full peptide tracker + every claim ranked by real human studies — plus frontier research before it goes mainstream.")
                .font(PBType.sans(15, weight: .heavy))
                .foregroundColor(PB.Text.primary)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.85)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    // MARK: - Peptide pass

    private var compactProofStrip: some View {
        HStack(spacing: 8) {
            miniProof("Full tracker")
            miniProof("Every claim cited")
            miniProof("200+ peptides")
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    // MARK: - Value pillars

    private var valuePillars: some View {
        VStack(spacing: 8) {
            pillarRow(
                icon: "checklist",
                title: "Track your whole protocol",
                detail: "Doses, reminders, injection-site rotation, and a daily diary — your entire stack in one place."
            )
            pillarRow(
                icon: "doc.text.magnifyingglass",
                title: "Know the real evidence",
                detail: "Every peptide ranked by actual human studies, every claim linked to its source. Cut straight through the hype."
            )
            pillarRow(
                icon: "sparkles",
                title: "Stay ahead of the curve",
                detail: "Frontier peptides and emerging research, tracked before they hit the mainstream."
            )
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private func pillarRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous)
                    .fill(PB.Accent.bg)
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .heavy))
                    .foregroundColor(PB.Accent.a300)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(PBType.sans(15, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                Text(detail)
                    .font(PBType.sans(13, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(PB.Hairline.regular, lineWidth: 1)
                )
        )
    }

    private var secretLabHeroCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [PB.Gold.g500.opacity(0.26), PB.Section.bibleMagenta.opacity(0.12), PB.Surface.bg3],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl, style: .continuous)
                        .stroke(PB.Gold.g500.opacity(0.45), lineWidth: 1.4)
                )
                .shadow(color: PB.Gold.g500.opacity(0.18), radius: 24, y: 12)

            VStack(alignment: .leading, spacing: PB.Space.s4) {
                HStack(spacing: PB.Space.s3) {
                    passOrb
                    VStack(alignment: .leading, spacing: 8) {
                        Text("FRONTIER ACCESS")
                            .font(PBType.mono(10, weight: .heavy))
                            .tracking(1.4)
                            .foregroundColor(PB.Gold.g500)
                        Text("See frontier signals before they trend.")
                            .font(PBType.sans(21, weight: .heavy, relativeTo: .title3))
                            .foregroundColor(.white)
                            .lineLimit(2)
                            .minimumScaleFactor(0.82)
                            .allowsTightening(true)
                    }
                    Spacer()
                }

                HStack(spacing: 7) {
                    miniProof("\(briefCount) briefs")
                    miniProof("Hype ranks")
                    miniProof("Sources")
                }
            }
            .padding(PB.Space.s4)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
    }

    private var briefCount: Int {
        ArticleCatalog.build().filter { $0.category == .secretLab }.count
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
            .font(PBType.sans(11.5, weight: .heavy, relativeTo: .caption))
            .foregroundColor(PB.Text.primary)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .padding(.horizontal, 9)
            .frame(height: 28)
            .background(Capsule().fill(Color.white.opacity(0.08)))
    }

    // MARK: - Plan selector

    private var planSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Choose your pass")
                .font(PBType.sans(17, weight: .heavy))
                .foregroundColor(PB.Text.primary)
                .padding(.horizontal, 4)

            VStack(spacing: 6) {
                planRow(plan: .yearly, displayName: "Annual", badge: "BEST VALUE",
                        fallbackSub: "per year",
                        note: annualPlanNote)
                planRow(plan: .monthly, displayName: "Monthly", badge: nil,
                        fallbackSub: "per month",
                        note: "Cancel anytime")
                if subscriptionService.product(for: .lifetime) != nil {
                    planRow(plan: .lifetime, displayName: "Lifetime", badge: "ONE-TIME",
                            fallbackSub: "forever",
                            note: "Pay once")
                }
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 14)
    }

    private var annualPlanNote: String {
        guard let yearly = subscriptionService.product(for: .yearly),
              let monthly = subscriptionService.product(for: .monthly),
              yearly.price > 0,
              monthly.price > 0 else {
            return "Best value"
        }

        let yearlyMonthlyEquivalent = NSDecimalNumber(decimal: yearly.price / Decimal(12))
        let monthlyPrice = NSDecimalNumber(decimal: monthly.price)
        let savings = max(0, 1 - yearlyMonthlyEquivalent.doubleValue / monthlyPrice.doubleValue)
        let percent = Int((savings * 100).rounded())
        return "\(yearly.displayPrice)/yr · save \(percent)%"
    }

    private func planRow(
        plan: SubscriptionService.SubscriptionPlan,
        displayName: String,
        badge: String?,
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
                    Text(product?.displayPrice ?? "Unavailable")
                        .font(PBType.mono(16, weight: .semibold))
                        .foregroundColor(isOn ? PB.Accent.a300 : PB.Text.primary)
                        .tracking(-0.2)
                    Text(product == nil ? "App Store" : fallbackSub).pbMicro()
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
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

    // MARK: - Footer links

    private var footerLinks: some View {
        VStack(spacing: 7) {
            HStack(spacing: 14) {
                Button("Restore") { Task { await restorePurchases() } }
                Link("Terms", destination: termsURL)
                Link("Privacy", destination: privacyURL)
            }
            .font(PBType.sans(11))
            .foregroundColor(PB.Text.tertiary)
            .buttonStyle(.plain)

            Text("Recurring billing. Pro content is research reference, not medical advice.")
                .pbMicro()
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    // MARK: - CTA bar

    private var ctaContent: some View {
        VStack(spacing: 8) {
            if let error = errorMessage {
                Text(error).pbMicro(color: PB.Semantic.err).multilineTextAlignment(.center)
            }

            paywallReview

            VStack(spacing: 3) {
                Text(selectedPlanBillingTitle)
                    .font(PBType.sans(19, weight: .heavy, relativeTo: .headline))
                    .foregroundColor(PB.Text.primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.82)

                Text(selectedPlanBillingSubtitle)
                    .font(PBType.sans(12, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.88)
            }

            Button { Task { await handlePrimaryCTA() } } label: {
                HStack {
                    if isPurchasing || (subscriptionService.product(for: selectedPlan) == nil && isRestoring) {
                        ProgressView().tint(PB.Surface.bg0)
                    } else {
                        Text(primaryButtonTitle)
                    }
                }
            }
            .buttonStyle(PBSolidButtonStyle(tone: .accent))
            .disabled(isPurchasing || isRestoring)
            .opacity(subscriptionService.product(for: selectedPlan) == nil ? 0.78 : 1)

            Text(selectedPlanTerms)
                .font(PBType.sans(11, weight: .semibold))
                .foregroundColor(PB.Text.primary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.88)
        }
    }

    private var paywallReview: some View {
        VStack(spacing: 3) {
            HStack(spacing: 2) {
                ForEach(0..<5, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(PB.Gold.g500)
                }
            }
            Text("\"The cleanest peptide research app I've tested.\"")
                .font(PBType.sans(12, weight: .semibold))
                .foregroundColor(PB.Text.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(1)
                .minimumScaleFactor(0.82)
        }
    }

    private var ctaFinePrint: String {
        if subscriptionService.product(for: selectedPlan) == nil {
            return "Subscription options load from the App Store."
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

    private var primaryButtonTitle: String {
        guard subscriptionService.product(for: selectedPlan) != nil else {
            return "Load App Store Pricing"
        }

        switch selectedPlan {
        case .monthly:
            return "Subscribe Monthly"
        case .yearly:
            return "Subscribe Annually"
        case .lifetime:
            return "Buy Lifetime Access"
        case .free:
            return "Continue"
        }
    }

    private var selectedPlanBillingTitle: String {
        guard let product = subscriptionService.product(for: selectedPlan) else {
            return "App Store pricing unavailable"
        }

        if selectedPlan == .lifetime {
            return "\(product.displayName): \(product.displayPrice)"
        }

        let frequency = product.subscription.map { periodText($0.subscriptionPeriod) } ?? frequencyFallback
        return "\(product.displayName): \(product.displayPrice)/\(frequency)"
    }

    private var selectedPlanBillingSubtitle: String {
        guard let product = subscriptionService.product(for: selectedPlan) else {
            return "Pricing loads directly from the App Store."
        }

        if selectedPlan == .lifetime {
            return "One-time App Store purchase."
        }

        let frequency = product.subscription.map { periodText($0.subscriptionPeriod) } ?? frequencyFallback
        return "Auto-renews every \(frequency) until cancelled."
    }

    private var selectedPlanTerms: String {
        guard let product = subscriptionService.product(for: selectedPlan) else {
            return "Terms and Privacy links are available below."
        }

        if selectedPlan == .lifetime {
            return "\(product.displayPrice) one-time purchase. No subscription."
        }

        let frequency = product.subscription.map { periodText($0.subscriptionPeriod) } ?? frequencyFallback
        if let trial = trialText(for: product) {
            return "\(trial) available; then \(product.displayPrice)/\(frequency). Cancel anytime."
        }
        return "\(product.displayPrice)/\(frequency). Cancel anytime."
    }

    private var frequencyFallback: String {
        switch selectedPlan {
        case .free:
            return "trial"
        case .monthly:
            return "month"
        case .yearly:
            return "year"
        case .lifetime:
            return "lifetime"
        }
    }

    private func trialText(for product: Product) -> String? {
        guard let offer = product.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else {
            return nil
        }
        return "\(offer.period.value)-\(periodUnitText(offer.period.unit, value: offer.period.value)) free trial"
    }

    private func periodText(_ period: Product.SubscriptionPeriod) -> String {
        if period.value == 1 {
            return periodUnitText(period.unit, value: period.value)
        }
        return "\(period.value) \(periodUnitText(period.unit, value: period.value))"
    }

    private func periodUnitText(_ unit: Product.SubscriptionPeriod.Unit, value: Int) -> String {
        let singular: String
        switch unit {
        case .day:
            singular = "day"
        case .week:
            singular = "week"
        case .month:
            singular = "month"
        case .year:
            singular = "year"
        @unknown default:
            singular = "period"
        }
        return value == 1 ? singular : "\(singular)s"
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
            errorMessage = "Subscription options are temporarily unavailable. Please try again later."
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
            print("PeptideBible purchase failed for \(product.id): \(error)")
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

            Standard Apple Terms of Use (EULA):
            https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
            """
        case .privacy:
            """
            Peptide Bible stores your onboarding choices, tracker logs, and reminder preferences on device to power the tracker experience.

            Purchase status and purchase history are processed through Apple/StoreKit and RevenueCat for entitlement validation, restore purchases, and subscription management. We do not sell personal health information.

            If cloud sync or account features are added later, this policy will be updated before those features ship.

            Privacy Policy:
            https://peptidebible-support.vercel.app/privacy
            """
        }
    }

    var url: URL {
        switch self {
        case .terms:
            return URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
        case .privacy:
            return URL(string: "https://peptidebible-support.vercel.app/privacy")!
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

                Link("Open \(document.title)", destination: document.url)
                    .font(PBType.sans(15, weight: .heavy))
                    .foregroundColor(PB.Accent.a300)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 24)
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
