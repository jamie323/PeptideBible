import SwiftUI
import SwiftData

// MARK: - Injection Site Map
// Anatomically-grounded injection site picker. Two custom body silhouettes
// (front + back) with labeled injection zones drawn as highlighted areas,
// not random dots. Each zone can be tapped to show details, recent usage,
// and a guide to correct placement.

struct InjectionSiteMapView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \DoseLog.timestamp, order: .reverse) private var doseLogs: [DoseLog]

    @State private var view: BodyView = .front
    @State private var selectedSite: InjectionSite?

    enum BodyView: String, CaseIterable, Identifiable {
        case front = "Front"
        case back = "Back"
        var id: String { rawValue }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: PB.Space.s6) {
                header

                // Front/Back toggle
                Picker("View", selection: $view) {
                    ForEach(BodyView.allCases) { v in
                        Text(v.rawValue).tag(v)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                // Body with labeled zones
                ZStack {
                    if view == .front {
                        FrontBodyView(
                            selectedSite: $selectedSite,
                            siteUsageCount: siteUsageCount
                        )
                    } else {
                        BackBodyView(
                            selectedSite: $selectedSite,
                            siteUsageCount: siteUsageCount
                        )
                    }
                }
                .frame(height: 480)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [PB.Section.cardDarkElevated, PB.Section.deepSpaceNavy],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xxl))
                .padding(.horizontal)

                // Selected site card
                if let site = selectedSite {
                    SiteDetailCard(
                        site: site,
                        usageCount: siteUsageCount[site] ?? 0,
                        lastUsed: lastUsedDate(for: site),
                        recommendation: recommendation(for: site)
                    )
                    .padding(.horizontal)
                    .transition(.scale.combined(with: .opacity))
                }

                // Rotation schedule summary
                rotationList

                Spacer(minLength: PB.Space.s9)
            }
            .padding(.top, PB.Space.s2)
        }
        .background(PB.Section.deepSpaceNavy)
        .navigationTitle("Injection Sites")
        .onChange(of: view) { _, newView in
            if let selectedSite, selectedSite.bodyView != newView {
                self.selectedSite = nil
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: PB.Space.s2) {
            Text("ROTATION GUIDE")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .tracking(1.5)
                .foregroundStyle(PB.Section.electricBlue)

            Text("Tap a shaded zone to review placement and recent usage")
                .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                .foregroundStyle(PB.Text.primary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)

            Text("Use this as a simple rotation reference so you can spread injections more consistently across available areas.")
                .font(PBType.bodySmall)
                .foregroundStyle(PB.Text.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal)
    }

    // MARK: - Usage data

    private var siteUsageCount: [InjectionSite: Int] {
        var counts: [InjectionSite: Int] = [:]
        for log in doseLogs {
            if let raw = log.injectionSite, let site = InjectionSite.fromLogValue(raw) {
                counts[site, default: 0] += 1
            }
        }
        return counts
    }

    private func lastUsedDate(for site: InjectionSite) -> Date? {
        doseLogs.first { log in
            guard let raw = log.injectionSite else { return false }
            return InjectionSite.fromLogValue(raw) == site
        }?.timestamp
    }

    private func recommendation(for site: InjectionSite) -> String {
        let count = siteUsageCount[site] ?? 0
        let minUsage = siteUsageCount.values.min() ?? 0
        if count == 0 { return "Never used — safe to inject here" }
        if count == minUsage { return "Least recently used — good rotation choice" }
        guard let last = lastUsedDate(for: site) else { return "" }
        let days = Calendar.current.dateComponents([.day], from: last, to: .now).day ?? 0
        if days >= 3 { return "Last used \(days)d ago — rested and ready" }
        return "Used \(days)d ago — consider rotating to a different zone"
    }

    // MARK: - Rotation list

    private var rotationList: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Rotation Snapshot")
                    .font(PBType.title2)
                    .foregroundStyle(PB.Text.primary)
                Text("A quick count for the visible \(view.rawValue.lowercased()) zones.")
                    .font(PBType.sans(13, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.secondary)
            }
            .padding(.horizontal)

            VStack(spacing: PB.Space.s2) {
                ForEach(InjectionSite.sites(for: view)) { site in
                    let count = siteUsageCount[site] ?? 0
                    HStack(spacing: PB.Space.s4) {
                        Image(systemName: site.icon)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(site.tint)
                            .frame(width: 36, height: 36)
                            .background(site.tint.opacity(0.15))
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(site.displayName)
                                .font(PBType.label)
                                .foregroundStyle(PB.Text.primary)
                            Text(site.anatomyNote)
                                .font(PBType.micro)
                                .foregroundStyle(PB.Text.tertiary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(count)")
                                .font(PBType.sans(22, weight: .heavy))
                                .foregroundStyle(count == 0 ? PB.Text.tertiary : PB.Section.journeyEmerald)
                            Text("uses")
                                .font(PBType.micro)
                                .foregroundStyle(PB.Text.tertiary)
                        }
                    }
                    .padding(PB.Space.s4)
                    .background(PB.Section.cardDark)
                    .clipShape(RoundedRectangle(cornerRadius: PB.Radius.lg))
                    .padding(.horizontal)
                }
            }
        }
    }
}

// MARK: - Site detail card

private struct SiteDetailCard: View {
    let site: InjectionSite
    let usageCount: Int
    let lastUsed: Date?
    let recommendation: String

    var body: some View {
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            HStack {
                Image(systemName: site.icon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(site.tint)
                    .frame(width: 44, height: 44)
                    .background(site.tint.opacity(0.18))
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 2) {
                    Text(site.displayName)
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Text.primary)
                    Text(site.anatomyNote)
                        .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                        .foregroundStyle(PB.Text.secondary)
                }
                Spacer()
            }

            VStack(alignment: .leading, spacing: PB.Space.s2) {
                DetailGuideRow(icon: "ruler", label: "Placement", text: site.placementGuide)
                DetailGuideRow(icon: "syringe.fill", label: "Route", text: site.preferredRoute)
                DetailGuideRow(icon: "exclamationmark.triangle.fill", label: "Avoid", text: site.avoidNote)
            }

            HStack(spacing: PB.Space.s6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(usageCount)")
                        .font(PBType.sans(28, weight: .heavy))
                        .foregroundStyle(PB.Section.journeyEmerald)
                    Text("Total uses")
                        .font(PBType.micro)
                        .foregroundStyle(PB.Text.tertiary)
                }
                Divider().frame(height: 40).background(PB.Text.tertiary.opacity(0.25))
                VStack(alignment: .leading, spacing: 2) {
                    Text(lastUsedText)
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Text.primary)
                    Text("Last used")
                        .font(PBType.micro)
                        .foregroundStyle(PB.Text.tertiary)
                }
                Spacer()
            }

            HStack(spacing: PB.Space.s2) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(PB.Semantic.ok)
                Text(recommendation)
                    .font(PBType.bodySmall)
                    .foregroundStyle(PB.Semantic.ok)
            }
            .padding(PB.Space.s2 + 2)
            .background(PB.Semantic.ok.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: PB.Radius.compact))
        }
        .pbCard(accent: site.tint)
    }

    private var lastUsedText: String {
        guard let date = lastUsed else { return "Never" }
        let days = Calendar.current.dateComponents([.day], from: date, to: .now).day ?? 0
        if days == 0 { return "Today" }
        if days == 1 { return "Yesterday" }
        return "\(days)d ago"
    }
}

private struct DetailGuideRow: View {
    let icon: String
    let label: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: PB.Space.s2) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(PB.Section.journeyEmerald)
                .frame(width: 22, alignment: .center)
            VStack(alignment: .leading, spacing: 2) {
                Text(label.uppercased())
                    .font(PBType.micro)
                    .foregroundStyle(PB.Text.tertiary)
                Text(text)
                    .font(PBType.bodySmall)
                    .foregroundStyle(PB.Text.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

// MARK: - Front body

private struct FrontBodyView: View {
    @Binding var selectedSite: InjectionSite?
    let siteUsageCount: [InjectionSite: Int]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                // Silhouette (fill)
                BodySilhouette(view: .front)
                    .fill(PB.Section.bibleViolet.opacity(0.08))
                    .frame(width: w * 0.72, height: h * 0.94)
                // Silhouette (stroke)
                BodySilhouette(view: .front)
                    .stroke(PB.Section.neonCyan.opacity(0.5), lineWidth: 1.5)
                    .frame(width: w * 0.72, height: h * 0.94)

                // Zones — positioned relative to body center
                // Deltoids
                AnatomicalZone(
                    site: .deltoidLeft,
                    binding: $selectedSite,
                    usage: siteUsageCount[.deltoidLeft] ?? 0
                )
                .frame(width: w * 0.12, height: h * 0.09)
                .position(x: w * 0.32, y: h * 0.17)

                AnatomicalZone(
                    site: .deltoidRight,
                    binding: $selectedSite,
                    usage: siteUsageCount[.deltoidRight] ?? 0
                )
                .frame(width: w * 0.12, height: h * 0.09)
                .position(x: w * 0.68, y: h * 0.17)

                // Abdomen — paired left/right of navel, well below ribs
                AnatomicalZone(
                    site: .abdomenLeft,
                    binding: $selectedSite,
                    usage: siteUsageCount[.abdomenLeft] ?? 0
                )
                .frame(width: w * 0.16, height: h * 0.12)
                .position(x: w * 0.42, y: h * 0.42)

                AnatomicalZone(
                    site: .abdomenRight,
                    binding: $selectedSite,
                    usage: siteUsageCount[.abdomenRight] ?? 0
                )
                .frame(width: w * 0.16, height: h * 0.12)
                .position(x: w * 0.58, y: h * 0.42)

                // Thighs — outer/anterior, mid-thigh
                AnatomicalZone(
                    site: .thighLeft,
                    binding: $selectedSite,
                    usage: siteUsageCount[.thighLeft] ?? 0
                )
                .frame(width: w * 0.12, height: h * 0.14)
                .position(x: w * 0.38, y: h * 0.70)

                AnatomicalZone(
                    site: .thighRight,
                    binding: $selectedSite,
                    usage: siteUsageCount[.thighRight] ?? 0
                )
                .frame(width: w * 0.12, height: h * 0.14)
                .position(x: w * 0.62, y: h * 0.70)
            }
            .frame(width: w, height: h)
        }
    }
}

// MARK: - Back body

private struct BackBodyView: View {
    @Binding var selectedSite: InjectionSite?
    let siteUsageCount: [InjectionSite: Int]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                BodySilhouette(view: .back)
                    .fill(PB.Section.bibleViolet.opacity(0.08))
                    .frame(width: w * 0.72, height: h * 0.94)
                BodySilhouette(view: .back)
                    .stroke(PB.Section.neonCyan.opacity(0.5), lineWidth: 1.5)
                    .frame(width: w * 0.72, height: h * 0.94)

                // Upper outer glutes (dorsogluteal zone — upper-outer quadrant)
                AnatomicalZone(
                    site: .gluteLeft,
                    binding: $selectedSite,
                    usage: siteUsageCount[.gluteLeft] ?? 0
                )
                .frame(width: w * 0.14, height: h * 0.10)
                .position(x: w * 0.37, y: h * 0.53)

                AnatomicalZone(
                    site: .gluteRight,
                    binding: $selectedSite,
                    usage: siteUsageCount[.gluteRight] ?? 0
                )
                .frame(width: w * 0.14, height: h * 0.10)
                .position(x: w * 0.63, y: h * 0.53)
            }
            .frame(width: w, height: h)
        }
    }
}

// MARK: - Anatomical zone button

private struct AnatomicalZone: View {
    let site: InjectionSite
    @Binding var binding: InjectionSite?
    let usage: Int

    @State private var pulse = false

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                binding = site
            }
        } label: {
            ZStack {
                // Highlighted zone ellipse
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [site.tint.opacity(0.65), site.tint.opacity(0.15)],
                            center: .center,
                            startRadius: 4,
                            endRadius: 60
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 40, style: .continuous)
                            .stroke(
                                isSelected ? site.tint : site.tint.opacity(0.7),
                                lineWidth: isSelected ? 3 : 1.5
                            )
                    )
                    .scaleEffect(pulse && !isSelected ? 1.06 : 1)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: pulse)

                VStack(spacing: 1) {
                    Image(systemName: site.icon)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                    if usage > 0 {
                        Text("\(usage)")
                            .font(.system(size: 10, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)
                    }
                }
            }
        }
        .onAppear { pulse = true }
    }

    private var isSelected: Bool { binding == site }
}

// MARK: - Body silhouette shape

private struct BodySilhouette: Shape {
    enum Direction { case front, back }
    let view: Direction

    func path(in rect: CGRect) -> Path {
        // Normalised control points scaled to rect.
        // This is a simple symmetric humanoid silhouette: head, neck,
        // shoulders, torso, waist, hips, thighs, lower legs, feet.
        var path = Path()
        let w = rect.width
        let h = rect.height

        // Head (top center)
        let headRadius = w * 0.12
        let headCenter = CGPoint(x: w / 2, y: headRadius + h * 0.01)
        path.addEllipse(in: CGRect(
            x: headCenter.x - headRadius,
            y: headCenter.y - headRadius,
            width: headRadius * 2,
            height: headRadius * 2.05
        ))

        // Body outline — trace a closed path from neck around body
        let neckTop = CGPoint(x: w / 2, y: headCenter.y + headRadius * 0.95)
        let neckL = CGPoint(x: w * 0.44, y: h * 0.14)
        let neckR = CGPoint(x: w * 0.56, y: h * 0.14)

        let shoulderL = CGPoint(x: w * 0.18, y: h * 0.19)
        let shoulderR = CGPoint(x: w * 0.82, y: h * 0.19)

        let armpitL = CGPoint(x: w * 0.26, y: h * 0.27)
        let armpitR = CGPoint(x: w * 0.74, y: h * 0.27)

        let waistL = CGPoint(x: w * 0.32, y: h * 0.48)
        let waistR = CGPoint(x: w * 0.68, y: h * 0.48)

        let hipL = CGPoint(x: w * 0.28, y: h * 0.58)
        let hipR = CGPoint(x: w * 0.72, y: h * 0.58)

        let thighOuterL = CGPoint(x: w * 0.30, y: h * 0.66)
        let thighOuterR = CGPoint(x: w * 0.70, y: h * 0.66)

        let kneeOuterL = CGPoint(x: w * 0.34, y: h * 0.78)
        let kneeOuterR = CGPoint(x: w * 0.66, y: h * 0.78)

        let ankleL = CGPoint(x: w * 0.38, y: h * 0.95)
        let ankleR = CGPoint(x: w * 0.62, y: h * 0.95)

        let crotch = CGPoint(x: w * 0.50, y: h * 0.62)

        // Arms — hanging straight down
        let elbowL = CGPoint(x: w * 0.14, y: h * 0.38)
        let elbowR = CGPoint(x: w * 0.86, y: h * 0.38)
        let wristL = CGPoint(x: w * 0.18, y: h * 0.55)
        let wristR = CGPoint(x: w * 0.82, y: h * 0.55)
        let armInnerL = CGPoint(x: w * 0.28, y: h * 0.38)
        let armInnerR = CGPoint(x: w * 0.72, y: h * 0.38)

        // Begin outline at left neck
        path.move(to: neckL)
        path.addQuadCurve(to: shoulderL, control: CGPoint(x: w * 0.30, y: h * 0.14))
        // Down outer left arm
        path.addQuadCurve(to: elbowL, control: CGPoint(x: w * 0.12, y: h * 0.28))
        path.addQuadCurve(to: wristL, control: CGPoint(x: w * 0.14, y: h * 0.48))
        // Around wrist
        path.addQuadCurve(to: armInnerL, control: CGPoint(x: w * 0.22, y: h * 0.56))
        // Up inner left arm to armpit
        path.addQuadCurve(to: armpitL, control: CGPoint(x: w * 0.26, y: h * 0.32))
        // Down side of torso
        path.addQuadCurve(to: waistL, control: CGPoint(x: w * 0.30, y: h * 0.38))
        path.addQuadCurve(to: hipL, control: CGPoint(x: w * 0.26, y: h * 0.53))
        path.addQuadCurve(to: thighOuterL, control: CGPoint(x: w * 0.28, y: h * 0.62))
        path.addQuadCurve(to: kneeOuterL, control: CGPoint(x: w * 0.32, y: h * 0.72))
        path.addQuadCurve(to: ankleL, control: CGPoint(x: w * 0.36, y: h * 0.88))
        // Across feet
        path.addLine(to: CGPoint(x: w * 0.44, y: h * 0.97))
        // Up inner left leg
        path.addQuadCurve(to: crotch, control: CGPoint(x: w * 0.46, y: h * 0.80))
        // Down inner right leg
        path.addQuadCurve(to: CGPoint(x: w * 0.56, y: h * 0.97), control: CGPoint(x: w * 0.54, y: h * 0.80))
        path.addLine(to: ankleR)
        path.addQuadCurve(to: kneeOuterR, control: CGPoint(x: w * 0.64, y: h * 0.88))
        path.addQuadCurve(to: thighOuterR, control: CGPoint(x: w * 0.68, y: h * 0.72))
        path.addQuadCurve(to: hipR, control: CGPoint(x: w * 0.72, y: h * 0.62))
        path.addQuadCurve(to: waistR, control: CGPoint(x: w * 0.74, y: h * 0.53))
        path.addQuadCurve(to: armpitR, control: CGPoint(x: w * 0.70, y: h * 0.38))
        // Up inner right arm
        path.addQuadCurve(to: armInnerR, control: CGPoint(x: w * 0.74, y: h * 0.32))
        // Down inner right arm
        path.addQuadCurve(to: wristR, control: CGPoint(x: w * 0.78, y: h * 0.56))
        path.addQuadCurve(to: elbowR, control: CGPoint(x: w * 0.86, y: h * 0.48))
        path.addQuadCurve(to: shoulderR, control: CGPoint(x: w * 0.88, y: h * 0.28))
        path.addQuadCurve(to: neckR, control: CGPoint(x: w * 0.70, y: h * 0.14))
        // Close neck
        path.addLine(to: neckTop)
        path.addLine(to: neckL)
        path.closeSubpath()

        return path
    }
}

// MARK: - Injection Sites (model)

enum InjectionSite: String, CaseIterable, Identifiable {
    case abdomenLeft, abdomenRight
    case thighLeft, thighRight
    case deltoidLeft, deltoidRight
    case gluteLeft, gluteRight

    var id: String { rawValue }

    var bodyView: InjectionSiteMapView.BodyView {
        switch self {
        case .gluteLeft, .gluteRight:
            .back
        case .abdomenLeft, .abdomenRight, .thighLeft, .thighRight, .deltoidLeft, .deltoidRight:
            .front
        }
    }

    static func sites(for view: InjectionSiteMapView.BodyView) -> [InjectionSite] {
        allCases.filter { $0.bodyView == view }
    }

    var displayName: String {
        switch self {
        case .abdomenLeft: "Left Abdomen"
        case .abdomenRight: "Right Abdomen"
        case .thighLeft: "Left Outer Thigh"
        case .thighRight: "Right Outer Thigh"
        case .deltoidLeft: "Left Deltoid"
        case .deltoidRight: "Right Deltoid"
        case .gluteLeft: "Left Upper Glute"
        case .gluteRight: "Right Upper Glute"
        }
    }

    var anatomyNote: String {
        switch self {
        case .abdomenLeft, .abdomenRight:
            "Lower abdomen, 2\" from navel"
        case .thighLeft, .thighRight:
            "Outer middle third of thigh"
        case .deltoidLeft, .deltoidRight:
            "Upper outer arm, 2\" below shoulder"
        case .gluteLeft, .gluteRight:
            "Upper-outer quadrant of buttock"
        }
    }

    var placementGuide: String {
        switch self {
        case .abdomenLeft, .abdomenRight:
            "Pinch a fold of skin at least 2 inches (5 cm) away from the belly button, below the ribs and above the hip bone. Insert at a 45–90° angle into the fat layer."
        case .thighLeft, .thighRight:
            "Middle third of the outer thigh, halfway between the hip and the knee. Avoid the inner thigh (near femoral artery)."
        case .deltoidLeft, .deltoidRight:
            "Upper outer arm, 2–3 inches below the bony tip of the shoulder (acromion). Form an inverted triangle between shoulder and armpit — centre of that triangle."
        case .gluteLeft, .gluteRight:
            "Upper-outer quadrant only. Divide the buttock into four quarters — use the top-outer quarter to avoid the sciatic nerve."
        }
    }

    var preferredRoute: String {
        switch self {
        case .abdomenLeft, .abdomenRight:
            "SC injection — common for GLP-1s and many peptide routines"
        case .thighLeft, .thighRight:
            "SC injection or IM injection"
        case .deltoidLeft, .deltoidRight:
            "IM injection preferred — limited fat for SC"
        case .gluteLeft, .gluteRight:
            "IM injection — deep muscle absorption"
        }
    }

    var avoidNote: String {
        switch self {
        case .abdomenLeft, .abdomenRight:
            "Avoid within 2 inches of the navel, over scars, moles, or bruised skin"
        case .thighLeft, .thighRight:
            "Never inject the inner thigh. Avoid the knee and groin areas"
        case .deltoidLeft, .deltoidRight:
            "Avoid the lower third of the arm and the shoulder joint"
        case .gluteLeft, .gluteRight:
            "Never the lower or inner buttock — risk of sciatic nerve injury"
        }
    }

    var icon: String {
        switch self {
        case .abdomenLeft, .abdomenRight: "circle.hexagongrid.fill"
        case .thighLeft, .thighRight: "figure.walk"
        case .deltoidLeft, .deltoidRight: "figure.arms.open"
        case .gluteLeft, .gluteRight: "oval.fill"
        }
    }

    var tint: Color {
        switch self {
        case .abdomenLeft, .abdomenRight: PB.Section.journeyEmerald
        case .thighLeft, .thighRight: PB.Section.electricBlue
        case .deltoidLeft, .deltoidRight: PB.Section.bibleViolet
        case .gluteLeft, .gluteRight: PB.Section.goalOrange
        }
    }

    static func fromLogValue(_ rawValue: String) -> InjectionSite? {
        let normalized = rawValue
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "-", with: " ")
            .replacingOccurrences(of: "_", with: " ")

        if let exact = allCases.first(where: {
            $0.rawValue.lowercased() == normalized ||
            $0.displayName.lowercased() == normalized
        }) {
            return exact
        }

        if normalized.contains("right") {
            if normalized.contains("abdomen") { return .abdomenRight }
            if normalized.contains("thigh") { return .thighRight }
            if normalized.contains("arm") || normalized.contains("deltoid") { return .deltoidRight }
            if normalized.contains("glute") { return .gluteRight }
        }

        if normalized.contains("left") {
            if normalized.contains("abdomen") { return .abdomenLeft }
            if normalized.contains("thigh") { return .thighLeft }
            if normalized.contains("arm") || normalized.contains("deltoid") { return .deltoidLeft }
            if normalized.contains("glute") { return .gluteLeft }
        }

        if normalized.contains("abdomen") { return .abdomenLeft }
        if normalized.contains("thigh") { return .thighLeft }
        if normalized.contains("upper arm") || normalized.contains("arm") || normalized.contains("deltoid") { return .deltoidLeft }
        if normalized.contains("glute") || normalized.contains("buttock") { return .gluteLeft }
        return nil
    }
}

#Preview {
    NavigationStack {
        InjectionSiteMapView()
    }
    .preferredColorScheme(.dark)
    .modelContainer(for: [DoseLog.self])
}
