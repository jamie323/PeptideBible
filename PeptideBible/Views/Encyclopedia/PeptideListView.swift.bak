import SwiftUI

struct PeptideListView: View {
    @State private var vm = PeptideListViewModel()
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.lg) {
                    compactHeader

                    // Category Filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: PBSpacing.sm) {
                            CategoryChip(
                                name: "All",
                                icon: "square.grid.2x2.fill",
                                isSelected: vm.selectedCategory == nil,
                                tint: PBColors.bibleViolet
                            ) {
                                vm.selectCategory(nil)
                            }

                            ForEach(PeptideCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    name: category.rawValue,
                                    icon: category.icon,
                                    isSelected: vm.selectedCategory == category,
                                    tint: PBColors.bibleViolet
                                ) {
                                    vm.selectCategory(category)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Peptide list
                    if vm.isLoading {
                        ProgressView()
                            .tint(PBColors.bibleViolet)
                            .padding(.top, 60)
                    } else if vm.filteredPeptides.isEmpty {
                        VStack(spacing: PBSpacing.md) {
                            Image(systemName: "magnifyingglass")
                                .font(.system(size: 50))
                                .foregroundStyle(PBColors.textMuted)
                            Text("No peptides found")
                                .font(PBFont.bodyLarge)
                                .foregroundStyle(PBColors.textMuted)
                        }
                        .padding(.top, 60)
                    } else {
                        LazyVStack(spacing: PBSpacing.sm) {
                            ForEach(vm.filteredPeptides) { peptide in
                                NavigationLink(value: peptide) {
                                    PeptideRowView(peptide: peptide)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }

                    Spacer(minLength: PBSpacing.xxl)
                }
                .padding(.top, PBSpacing.lg)
            }
            .pbSectionBackground(PBColors.bibleGradient, imageAsset: "HeroBible")
            .navigationTitle("Bible")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $vm.searchText, prompt: "Search \(vm.peptides.count) peptides...")
            .navigationDestination(for: Peptide.self) { peptide in
                PeptideDetailView(peptide: peptide)
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .task {
                await vm.loadPeptides()
            }
        }
    }

    // MARK: - Hero Stats Header

    private var compactHeader: some View {
        HStack(spacing: PBSpacing.sm) {
            CompactBibleStat(value: "\(vm.peptides.count)", label: "Profiles")
            CompactBibleStat(value: "\(vm.peptides.filter { $0.verificationStatus != .draft }.count)", label: "Verified")
            Button {
                showPaywall = true
            } label: {
                CompactBibleStat(value: "\(max(vm.peptides.count - vm.freePeptides.count, 0))", label: "Locked")
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal)
    }
}

struct CompactBibleStat: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(PBFont.statSmall)
                .foregroundStyle(.white)
            Text(label)
                .font(PBFont.labelMicro)
                .foregroundStyle(Color.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, PBSpacing.md)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
    }
}

// MARK: - Category Chip

struct CategoryChip: View {
    let name: String
    let icon: String
    let isSelected: Bool
    var tint: Color = PBColors.electricBlue
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: PBSpacing.xs) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                Text(name)
                    .font(PBFont.labelSmall)
            }
            .padding(.horizontal, PBSpacing.md)
            .padding(.vertical, PBSpacing.sm + 2)
            .background(isSelected ? tint : PBColors.cardDark)
            .foregroundStyle(isSelected ? .white : PBColors.textSecondary)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(isSelected ? .clear : tint.opacity(0.3), lineWidth: 1)
            )
        }
    }
}

// MARK: - Peptide Row

struct PeptideRowView: View {
    let peptide: Peptide

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            // Evidence circle
            ZStack {
                Circle()
                    .stroke(PBColors.bibleViolet.opacity(0.25), lineWidth: 4)
                    .frame(width: 54, height: 54)
                Circle()
                    .trim(from: 0, to: CGFloat(peptide.evidenceScore) / 100)
                    .stroke(evidenceColor, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .frame(width: 54, height: 54)
                    .rotationEffect(.degrees(-90))
                Text("\(peptide.evidenceScore)")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textPrimary)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: PBSpacing.xs) {
                    Text(peptide.name)
                        .font(PBFont.labelMedium)
                        .foregroundStyle(PBColors.textPrimary)
                        .lineLimit(1)
                    if peptide.trendDirection == .up {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.orange)
                    }
                }
                Text("\(peptide.category.rawValue) • \(evidenceBandText)")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textSecondary)
                Text(verificationText)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.textMuted)
            }

            Spacer(minLength: PBSpacing.sm)

            if peptide.isFree {
                Text("FREE")
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.bioGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(PBColors.bioGreen.opacity(0.18))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(PBColors.bioGreen.opacity(0.4), lineWidth: 1))
            } else {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(PBColors.moltenGold)
                    .padding(8)
                    .background(PBColors.moltenGold.opacity(0.15))
                    .clipShape(Circle())
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(PBColors.textMuted)
        }
        .pbCard(accent: PBColors.bibleViolet)
    }

    private var evidenceColor: Color {
        if peptide.evidenceScore >= 80 { return PBColors.bioGreen }
        if peptide.evidenceScore >= 50 { return PBColors.bibleViolet }
        return .orange
    }

    private var evidenceBandText: String {
        switch peptide.evidenceBand {
        case .approvedHumanUse:
            "Approved"
        case .lateStageClinical:
            "Late-stage"
        case .midStageClinical:
            "Mid-stage"
        case .earlyStageClinical:
            "Early-stage"
        case .preclinical:
            "Preclinical"
        case .unclear:
            "Draft"
        }
    }

    private var verificationText: String {
        switch peptide.verificationStatus {
        case .verified:
            "Verified source packet"
        case .partiallyVerified:
            "Partially verified"
        case .draft:
            "Draft profile"
        case .blocked:
            "Blocked"
        }
    }
}

#Preview {
    PeptideListView()
        .preferredColorScheme(.dark)
}
