import SwiftUI
import SwiftData

struct MyStackView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<ActivePeptide> { $0.isActive }, sort: \ActivePeptide.startDate)
    private var activePeptides: [ActivePeptide]

    @State private var activeSheet: StackSheet?
    @State private var justAdded = false

    var body: some View {
        ScrollView {
            VStack(spacing: PB.Space.s3) {
                stackHeader

                if activePeptides.isEmpty {
                    EmptyStackCard(
                        actionTitle: JourneyScreenCopy.emptyStateActionTitle,
                        onAction: {
                            activeSheet = .picker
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
                        activeSheet = .picker
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Another")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBSolidButtonStyle(tone: .accent))
                    .padding(.top, PB.Space.s2)
                }
            }
            .padding(PB.Space.s4)
        }
        .background(PB.Surface.bg1)
        .navigationTitle("Tracker")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    activeSheet = .picker
                } label: {
                    Label("Add peptide", systemImage: "plus.circle.fill")
                }
                .foregroundColor(PB.Accent.a300)
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .picker:
                PeptidePickerSheet(activePeptideIDs: activePeptides.map(\.peptideID)) { peptide in
                    activeSheet = .add(peptide)
                }
            case .add(let peptide):
                AddToStackSheet(peptide: peptide) { active in
                    guard !StackMembership.isAlreadyTracking(
                        peptideID: active.peptideID,
                        activePeptideIDs: activePeptides.map(\.peptideID)
                    ) else {
                        activeSheet = nil
                        return
                    }
                    let stackCountBefore = (try? modelContext.fetchCount(FetchDescriptor<ActivePeptide>())) ?? 0
                    modelContext.insert(active)
                    try? modelContext.save()
                    activeSheet = nil
                    justAdded = true
                    if stackCountBefore == 0 {
                        CelebrationManager.shared.trigger(.firstStackAdd)
                    }
                }
                .presentationDetents([.medium, .large])
            }
        }
        .overlay(alignment: .top) {
            if justAdded {
                AddedToStackToast()
                    .padding(.top, PB.Space.s4)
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
        VStack(alignment: .leading, spacing: PB.Space.s2) {
            Text("ACTIVE ITEMS")
                .pbMicro(color: PB.Accent.a300)

            Text(activePeptides.isEmpty ? JourneyScreenCopy.stackHeaderEmptyTitle : JourneyScreenCopy.stackHeaderTitle)
                .font(PBType.title1)
                .foregroundColor(PB.Text.primary)

            if activePeptides.isEmpty {
                Text("Add one peptide to start logging.")
                    .font(PBType.body)
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(PB.Space.s4)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }
}

private enum StackSheet: Identifiable {
    case picker
    case add(Peptide)

    var id: String {
        switch self {
        case .picker: "picker"
        case .add(let peptide): "add-\(peptide.id.uuidString)"
        }
    }
}

// MARK: - Peptide Picker Sheet

struct PeptidePickerSheet: View {
    var activePeptideIDs: [String] = []
    let onPick: (Peptide) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var peptides: [Peptide] = []
    @State private var isLoading = true

    private let subscriptionService = SubscriptionService.shared

    var filtered: [Peptide] {
        let accessible = peptides.filter {
            subscriptionService.canAccess($0) &&
            $0.isTrackableInPersonalLog &&
            !StackMembership.isAlreadyTracking(
                peptideID: $0.id.uuidString,
                activePeptideIDs: activePeptideIDs
            )
        }
        let matches = searchText.isEmpty ? accessible : accessible.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
        }
        return matches.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                PB.Surface.bg1.ignoresSafeArea()

                if isLoading {
                    ProgressView()
                        .tint(PB.Section.journeyEmerald)
                } else {
                    ScrollView {
                        LazyVStack(spacing: PB.Space.s2) {
                            if filtered.isEmpty {
                                VStack(spacing: PB.Space.s4) {
                                    Image(systemName: "magnifyingglass")
                                        .font(.system(size: 48))
                                        .foregroundColor(PB.Text.tertiary)
                                    Text("No loggable peptides available")
                                        .font(PBType.title3)
                                        .foregroundColor(PB.Text.primary)
                                    Text("Only profiles with linked sources can be added to Tracker logs. Watchlist and caution cards stay read-only.")
                                        .font(PBType.bodySmall)
                                        .foregroundColor(PB.Text.secondary)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.top, 80)
                                .padding(.horizontal, PB.Space.s6)
                            } else {
                                ForEach(filtered) { peptide in
                                    Button {
                                        onPick(peptide)
                                    } label: {
                                        HStack(spacing: PB.Space.s4) {
                                            Image(systemName: peptide.category.icon)
                                                .font(.system(size: 20, weight: .semibold))
                                                .foregroundColor(PB.Accent.a300)
                                                .frame(width: 48, height: 48)
                                                .background(Circle().fill(PB.Accent.bg))
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(peptide.name)
                                                    .font(PBType.title3)
                                                    .foregroundColor(PB.Text.primary)
                                                Text(peptide.category.rawValue)
                                                    .font(PBType.bodySmall)
                                                    .foregroundColor(PB.Text.secondary)
                                            }
                                            Spacer()
                                            Image(systemName: "plus.circle.fill")
                                                .font(.system(size: 24))
                                                .foregroundColor(PB.Accent.a300)
                                        }
                                        .padding(PB.Space.s4)
                                        .background(
                                            RoundedRectangle(cornerRadius: PB.Radius.lg)
                                                .fill(PB.Surface.bg3)
                                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
                                        )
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
                        .foregroundStyle(PB.Text.secondary)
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
        VStack(alignment: .leading, spacing: PB.Space.s4) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(peptide.peptideName)
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Text.primary)
                    Text("Tracking since \(peptide.startDate.formatted(.dateTime.month().day()))")
                        .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                        .foregroundStyle(PB.Text.secondary)
                }
                Spacer()
                Text(RouteDisplayName.make(peptide.route))
                    .font(PBType.micro)
                    .foregroundStyle(PB.Section.journeyEmerald)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(PB.Section.journeyEmerald.opacity(0.15))
                    .clipShape(Capsule())
            }

            HStack(spacing: PB.Space.s6) {
                InfoPill(label: "Amount", value: peptide.dosage)
                InfoPill(label: "Frequency", value: peptide.frequency.replacingOccurrences(of: "_", with: " "))
                if let supply = peptide.supplyRemaining {
                    InfoPill(label: "Supply", value: "\(String(format: "%.0f", supply)) \(peptide.supplyUnit ?? "")")
                }
            }

            HStack {
                Text("Reminder: \(String(format: "%02d:%02d", peptide.reminderHour, peptide.reminderMinute))")
                    .font(PBType.sans(13, relativeTo: .footnote))
                    .foregroundStyle(PB.Text.tertiary)
                Spacer()

                Button(role: .destructive) {
                    showRemoveConfirm = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(PB.Semantic.err)
                        .padding(8)
                        .background(PB.Semantic.err.opacity(0.15))
                        .clipShape(Circle())
                }
            }
        }
        .pbCard(accent: PB.Section.journeyEmerald)
        .confirmationDialog("Remove \(peptide.peptideName) from Tracker?", isPresented: $showRemoveConfirm, titleVisibility: .visible) {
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
                .font(PBType.micro)
                .foregroundStyle(PB.Text.tertiary)
            Text(value)
                .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                .foregroundStyle(PB.Text.primary)
        }
    }
}
