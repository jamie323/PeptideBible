import SwiftUI

struct InjectionSiteMapView: View {
    @State private var selectedSite: InjectionSite?

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                Text("Tap a site to view history or log an injection")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textSecondary)
                    .padding(.top)

                // Body outline with injection sites
                ZStack {
                    // Body silhouette placeholder
                    Image(systemName: "figure.stand")
                        .font(.system(size: 200))
                        .foregroundStyle(PBColors.textMuted.opacity(0.3))

                    // Injection site markers
                    ForEach(InjectionSite.allCases) { site in
                        Button {
                            selectedSite = site
                        } label: {
                            Circle()
                                .fill(selectedSite == site ? PBColors.electricBlue : PBColors.neonCyan.opacity(0.6))
                                .frame(width: 24, height: 24)
                                .overlay(
                                    Circle()
                                        .stroke(PBColors.electricBlue, lineWidth: selectedSite == site ? 2 : 0)
                                        .frame(width: 30, height: 30)
                                )
                        }
                        .offset(site.offset)
                    }
                }
                .frame(height: 340)

                // Selected site info
                if let site = selectedSite {
                    VStack(alignment: .leading, spacing: PBSpacing.md) {
                        Text(site.displayName)
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        HStack(spacing: PBSpacing.lg) {
                            VStack {
                                Text("0")
                                    .font(PBFont.statMedium)
                                    .foregroundStyle(PBColors.electricBlue)
                                Text("Total injections")
                                    .font(PBFont.labelMicro)
                                    .foregroundStyle(PBColors.textMuted)
                            }
                            VStack {
                                Text("--")
                                    .font(PBFont.statMedium)
                                    .foregroundStyle(PBColors.textSecondary)
                                Text("Last used")
                                    .font(PBFont.labelMicro)
                                    .foregroundStyle(PBColors.textMuted)
                            }
                        }

                        Text("Recommended: Use this site next")
                            .font(PBFont.bodySmall)
                            .foregroundStyle(PBColors.bioGreen)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard()
                    .padding(.horizontal)
                }

                // Site rotation list
                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    Text("Rotation Schedule")
                        .font(PBFont.sectionTitle)
                        .foregroundStyle(PBColors.textPrimary)
                        .padding(.horizontal)

                    ForEach(InjectionSite.allCases) { site in
                        HStack {
                            Circle()
                                .fill(PBColors.neonCyan)
                                .frame(width: 8, height: 8)
                            Text(site.displayName)
                                .font(PBFont.labelSmall)
                                .foregroundStyle(PBColors.textPrimary)
                            Spacer()
                            Text("Never used")
                                .font(PBFont.bodySmall)
                                .foregroundStyle(PBColors.textMuted)
                        }
                        .padding(.horizontal)
                    }
                }

                Spacer(minLength: PBSpacing.xxl)
            }
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("Injection Sites")
    }
}

// MARK: - Injection Sites

enum InjectionSite: String, CaseIterable, Identifiable {
    case abdomenLeft, abdomenRight
    case thighLeft, thighRight
    case deltoidLeft, deltoidRight
    case gluteLeft, gluteRight

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .abdomenLeft: "Left Abdomen"
        case .abdomenRight: "Right Abdomen"
        case .thighLeft: "Left Thigh"
        case .thighRight: "Right Thigh"
        case .deltoidLeft: "Left Deltoid"
        case .deltoidRight: "Right Deltoid"
        case .gluteLeft: "Left Glute"
        case .gluteRight: "Right Glute"
        }
    }

    var offset: CGSize {
        switch self {
        case .abdomenLeft: CGSize(width: -25, height: -20)
        case .abdomenRight: CGSize(width: 25, height: -20)
        case .thighLeft: CGSize(width: -20, height: 60)
        case .thighRight: CGSize(width: 20, height: 60)
        case .deltoidLeft: CGSize(width: -50, height: -70)
        case .deltoidRight: CGSize(width: 50, height: -70)
        case .gluteLeft: CGSize(width: -30, height: 10)
        case .gluteRight: CGSize(width: 30, height: 10)
        }
    }
}
