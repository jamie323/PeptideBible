import SwiftUI
import SwiftData

struct MyStackView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<ActivePeptide> { $0.isActive }, sort: \ActivePeptide.startDate)
    private var activePeptides: [ActivePeptide]

    @State private var showPicker = false
    @State private var pickedPeptide: Peptide?
    @State private var justAdded = false

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.md) {
                stackHeader

                if activePeptides.isEmpty {
                    EmptyStackCard(
                        actionTitle: JourneyScreenCopy.emptyStateActionTitle,
                        onAction: {
                            showPicker = true
                        }
                    )
                } else {
                    ForEach(activePeptides) { peptide in
                        StackItemCard(peptide: peptide) {
                            withAnimation {
                                modelContext.delete(peptide)
                                try? modelContext.save()
                            }
                        }
                    }

                    Button {
                        showPicker = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Another")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
                    .padding(.top, PBSpacing.md)
                }
            }
            .padding(.horizontal)
            .padding(.top)
        }
        .background(PBColors.deepSpaceNavy)
        .navigationTitle("My Stack")
        .sheet(isPresented: $showPicker) {
            PeptidePickerSheet { peptide in
                pickedPeptide = peptide
                showPicker = false
            }
        }
        .sheet(item: $pickedPeptide) { peptide in
            AddToStackSheet(peptide: peptide) { active in
                let stackCountBefore = (try? modelContext.fetchCount(FetchDescriptor<ActivePeptide>())) ?? 0
                modelContext.insert(active)
                try? modelContext.save()
                pickedPeptide = nil
                justAdded = true
                if stackCountBefore == 0 {
                    CelebrationManager.shared.trigger(.firstStackAdd)
                }
            }
            .presentationDetents([.medium, .large])
        }
        .overlay(alignment: .top) {
            if justAdded {
                AddedToStackToast()
                    .padding(.top, PBSpacing.md)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                            withAnimation { justAdded = false }
                        }
                    }
            }
        }
    }

    private var stackHeader: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            Text("ACTIVE STACK")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .tracking(1.5)
                .foregroundStyle(PBColors.journeyEmerald)

            Text(activePeptides.isEmpty ? JourneyScreenCopy.stackHeaderEmptyTitle : JourneyScreenCopy.stackHeaderTitle)
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)

            Text(JourneyScreenCopy.stackHeaderDetail)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pbCard(accent: PBColors.journeyEmerald)
    }
}

// MARK: - Peptide Picker Sheet

struct PeptidePickerSheet: View {
    let onPick: (Peptide) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var peptides: [Peptide] = []
    @State private var isLoading = true

    private let subscriptionService = SubscriptionService.shared

    var filtered: [Peptide] {
        let accessible = peptides.filter { subscriptionService.canAccess($0) }
        if searchText.isEmpty { return accessible }
        return accessible.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PBColors.deepSpaceNavy.ignoresSafeArea()

                if isLoading {
                    ProgressView()
                        .tint(PBColors.journeyEmerald)
                } else {
                    ScrollView {
                        LazyVStack(spacing: PBSpacing.sm) {
                            if filtered.isEmpty {
                                VStack(spacing: PBSpacing.md) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 48))
                                        .foregroundStyle(PBColors.textMuted)
                                    Text("No peptides available")
                                        .font(PBFont.bodyLarge)
                                        .foregroundStyle(PBColors.textSecondary)
                                    Text("Search the accessible library or unlock Bible Pass to build from the full curated catalog.")
                                        .font(PBFont.bodyMedium)
                                        .foregroundStyle(PBColors.textMuted)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.top, 80)
                                .padding(.horizontal, PBSpacing.lg)
                            } else {
                                ForEach(filtered) { peptide in
                                    Button {
                                        onPick(peptide)
                                    } label: {
                                        HStack(spacing: PBSpacing.md) {
                                            ZStack {
                                                Circle()
                                                    .fill(PBColors.journeyEmerald.opacity(0.15))
                                                    .frame(width: 44, height: 44)
                                                Image(systemName: peptide.category.icon)
                                                    .font(.system(size: 18, weight: .bold))
                                                    .foregroundStyle(PBColors.journeyEmerald)
                                            }
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(peptide.name)
                                                    .font(PBFont.labelLarge)
                                                    .foregroundStyle(PBColors.textPrimary)
                                                Text(peptide.category.rawValue)
                                                    .font(PBFont.labelSmall)
                                                    .foregroundStyle(PBColors.textSecondary)
                                            }
                                            Spacer()
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 22))
                                                .foregroundStyle(PBColors.journeyEmerald)
                                        }
                                        .pbCard(accent: PBColors.journeyEmerald)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Pick a Peptide")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search peptides…")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(PBColors.textSecondary)
                }
            }
            .task {
                await SupabaseService.shared.fetchPeptides()
                peptides = SupabaseService.shared.peptides
                isLoading = false
            }
        }
    }
}

struct StackItemCard: View {
    let peptide: ActivePeptide
    let onRemove: () -> Void

    @State private var showRemoveConfirm = false

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(peptide.peptideName)
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)
                    Text("Tracking since \(peptide.startDate.formatted(.dateTime.month().day()))")
                        .font(PBFont.labelSmall)
                        .foregroundStyle(PBColors.textSecondary)
                }
                Spacer()
                Text(peptide.route)
                    .font(PBFont.labelMicro)
                    .foregroundStyle(PBColors.journeyEmerald)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(PBColors.journeyEmerald.opacity(0.15))
                    .clipShape(Capsule())
            }

            HStack(spacing: PBSpacing.lg) {
                InfoPill(label: "Dose", value: peptide.dosage)
                InfoPill(label: "Frequency", value: peptide.frequency.replacingOccurrences(of: "_", with: " "))
                if let supply = peptide.supplyRemaining {
                    InfoPill(label: "Supply", value: "\(String(format: "%.0f", supply)) \(peptide.supplyUnit ?? "")")
                }
            }

            HStack {
                Text("Reminder: \(String(format: "%02d:%02d", peptide.reminderHour, peptide.reminderMinute))")
                    .font(PBFont.bodySmall)
                    .foregroundStyle(PBColors.textMuted)
                Spacer()

                Button(role: .destructive) {
                    showRemoveConfirm = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(PBColors.errorRed)
                        .padding(8)
                        .background(PBColors.errorRed.opacity(0.15))
                        .clipShape(Circle())
                }
            }
        }
        .pbCard(accent: PBColors.journeyEmerald)
        .confirmationDialog("Remove \(peptide.peptideName) from your stack?", isPresented: $showRemoveConfirm, titleVisibility: .visible) {
            Button("Remove", role: .destructive, action: onRemove)
            Button("Cancel", role: .cancel) { }
        }
    }
}

struct InfoPill: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(PBFont.labelMicro)
                .foregroundStyle(PBColors.textMuted)
            Text(value)
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textPrimary)
        }
    }
}
