import SwiftUI
import SwiftData

struct PeptideDetailView: View {
    let peptide: Peptide
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var vm: PeptideDetailViewModel
    @State private var showPaywall = false
    @State private var showAddToStack = false
    @State private var justAdded = false

    init(peptide: Peptide) {
        self.peptide = peptide
        self._vm = State(initialValue: PeptideDetailViewModel(peptide: peptide))
    }

    var body: some View {
        Group {
            if vm.canAccess {
                fullDetail
            } else {
                LockedPeptideView(peptide: peptide) {
                    showPaywall = true
                }
            }
        }
        .background(PBColors.deepSpaceNavy.ignoresSafeArea())
        .navigationTitle(peptide.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .sheet(isPresented: $showAddToStack) {
            AddToStackSheet(peptide: peptide) { active in
                let stackCountBefore = (try? modelContext.fetchCount(FetchDescriptor<ActivePeptide>())) ?? 0
                modelContext.insert(active)
                try? modelContext.save()
                justAdded = true
                showAddToStack = false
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

    // MARK: - Full detail (premium or free)

    private var fullDetail: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                headerBlock

                VStack(alignment: .leading, spacing: PBSpacing.sm) {
                    HStack {
                        Image(systemName: "checkmark.shield.fill")
                            .foregroundStyle(PBColors.bioGreen)
                        Text("Verification Snapshot")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)
                    }

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        TrustSignalRow(label: "Evidence band", value: vm.evidenceBandText)
                        TrustSignalRow(label: "Development stage", value: vm.developmentStageText)
                        TrustSignalRow(label: "Status", value: vm.verificationBadgeText)
                        if let lastVerifiedText = vm.lastVerifiedText {
                            TrustSignalRow(label: "Last verified", value: lastVerifiedText)
                        }
                        if !peptide.popularitySignal.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Research attention")
                                    .font(PBFont.labelSmall)
                                    .foregroundStyle(PBColors.textMuted)
                                Text(peptide.popularitySignal)
                                    .font(PBFont.bodySmall)
                                    .foregroundStyle(PBColors.textSecondary)
                            }
                        }
                    }
                }
                .pbCard(accent: PBColors.bibleViolet)
                .padding(.horizontal)

                researchSafetyNotice
                    .padding(.horizontal)

                VStack(spacing: PBSpacing.md) {
                    DetailSection(title: "What It Does", icon: "bolt.fill") {
                        Text(peptide.overview)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textPrimary)

                        if !peptide.benefits.isEmpty {
                            FlowLayout(spacing: 6) {
                                ForEach(peptide.benefits, id: \.self) { benefit in
                                    Text(benefit)
                                        .font(PBFont.labelSmall)
                                        .foregroundStyle(PBColors.bibleViolet)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(PBColors.bibleViolet.opacity(0.15))
                                        .clipShape(Capsule())
                                }
                            }
                        }
                    }

                    if vm.showsDosageSummary, let dosage = peptide.dosage {
                        DetailSection(title: "Reported Research Use", icon: "syringe.fill") {
                            VStack(alignment: .leading, spacing: PBSpacing.sm) {
                                DosageRow(label: "Typical Dose", value: dosage.typicalDose)
                                DosageRow(label: "Frequency", value: dosage.frequency)
                                DosageRow(label: "Cycle Length", value: dosage.cycleLength)
                                if let notes = dosage.notes, !notes.isEmpty {
                                    Divider().overlay(PBColors.textMuted.opacity(0.3))
                                    HStack(alignment: .top, spacing: PBSpacing.sm) {
                                        Image(systemName: "info.circle.fill")
                                            .font(.system(size: 14))
                                            .foregroundStyle(PBColors.electricBlue)
                                        Text(notes)
                                            .font(PBFont.bodyMedium)
                                            .foregroundStyle(PBColors.textSecondary)
                                    }
                                }

                                SourceListCaption(sources: vm.dosageSources)
                            }
                        }
                    } else {
                        DetailSection(title: "Reported Research Use", icon: "syringe.fill") {
                            unavailableCallout("A source-backed dosing summary is not published in this build for this peptide.")
                        }
                    }

                    DetailSection(title: "Administration Seen in Research", icon: "arrow.right.doc.on.clipboard") {
                        HStack(spacing: PBSpacing.sm) {
                            ForEach(peptide.administrationRoutes, id: \.self) { route in
                                Text(route.rawValue)
                                    .font(PBFont.labelMedium)
                                    .foregroundStyle(PBColors.textPrimary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(PBColors.cardDarkElevated)
                                    .clipShape(Capsule())
                            }
                        }
                    }

                    if vm.showsSafetySummary, let sideEffects = peptide.sideEffects {
                        DetailSection(title: "Side Effects & Risks", icon: "exclamationmark.triangle.fill") {
                            Text(sideEffects)
                                .font(PBFont.bodyMedium)
                                .foregroundStyle(PBColors.textPrimary)

                            SourceListCaption(sources: vm.safetySources)
                        }
                    } else {
                        DetailSection(title: "Side Effects & Risks", icon: "exclamationmark.triangle.fill") {
                            unavailableCallout("Safety copy stays hidden until it has a source-backed summary.")
                        }
                    }

                    if vm.showsHistorySummary, let history = peptide.history {
                        DetailSection(title: "History & Origin", icon: "clock.fill") {
                            Text(history)
                                .font(PBFont.bodyMedium)
                                .foregroundStyle(PBColors.textPrimary)

                            SourceListCaption(sources: peptide.historySources)
                        }
                    }

                    if !vm.allSources.isEmpty {
                        DetailSection(title: "Sources", icon: "link") {
                            VStack(alignment: .leading, spacing: PBSpacing.md) {
                                ForEach(Array(vm.allSources.enumerated()), id: \.offset) { _, source in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(source.title)
                                            .font(PBFont.labelMedium)
                                            .foregroundStyle(PBColors.textPrimary)

                                        Text("\(source.publisher) • \(source.sourceType.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)")
                                            .font(PBFont.labelSmall)
                                            .foregroundStyle(PBColors.textSecondary)

                                        Text(source.url)
                                            .font(PBFont.bodySmall)
                                            .foregroundStyle(PBColors.electricBlue)
                                            .textSelection(.enabled)

                                        if let notes = source.notes, !notes.isEmpty {
                                            Text(notes)
                                                .font(PBFont.bodySmall)
                                                .foregroundStyle(PBColors.textMuted)
                                        }
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)

                Button {
                    showAddToStack = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add to My Stack")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
                .padding(.horizontal)
                .padding(.bottom, PBSpacing.xl)
            }
        }
    }

    private var researchSafetyNotice: some View {
        VStack(alignment: .leading, spacing: PBSpacing.sm) {
            HStack(spacing: PBSpacing.sm) {
                Image(systemName: "exclamationmark.shield.fill")
                    .foregroundStyle(PBColors.moltenGold)
                Text("Research Summary")
                    .font(PBFont.labelLarge)
                    .foregroundStyle(PBColors.textPrimary)
            }

            Text("This content is provided for educational reference only. It does not replace advice from a licensed clinician, and reported dosing or administration details should not be treated as personal medical guidance.")
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textSecondary)
        }
        .pbCard(accent: PBColors.moltenGold)
    }

    private var headerBlock: some View {
        VStack(spacing: PBSpacing.sm) {
            HStack(spacing: PBSpacing.xs) {
                Image(systemName: peptide.category.icon)
                    .font(.system(size: 14, weight: .bold))
                Text(peptide.category.rawValue)
                    .font(PBFont.labelSmall)
            }
            .foregroundStyle(PBColors.neonCyan)
            .padding(.horizontal, PBSpacing.md)
            .padding(.vertical, PBSpacing.xs + 2)
            .background(PBColors.neonCyan.opacity(0.18))
            .clipShape(Capsule())

            Text(peptide.name)
                .font(.system(size: 40, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)

            Text(peptide.elevatorPitch)
                .font(PBFont.bodyMedium)
                .foregroundStyle(Color.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            HStack(spacing: PBSpacing.md) {
                StatBadge(icon: "chart.bar.fill", value: "\(peptide.evidenceScore)", label: "Evidence")
                StatBadge(icon: "number", value: "#\(peptide.popularityRank)", label: "Popularity")
                StatBadge(
                    icon: peptide.trendDirection == .up ? "arrow.up.right" : peptide.trendDirection == .down ? "arrow.down.right" : "arrow.right",
                    value: peptide.trendDirection.rawValue.capitalized,
                    label: "Trend"
                )
            }
        }
        .padding(.vertical, PBSpacing.lg)
        .padding(.horizontal)
        .frame(maxWidth: .infinity)
        .background(PBColors.bibleGradient)
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.xxl))
        .padding(.horizontal)
        .pbShadow(.violetGlow)
    }
}

// MARK: - Locked peptide (paywall preview)

struct LockedPeptideView: View {
    let peptide: Peptide
    let onUnlock: () -> Void
    @State private var shimmer = false

    var body: some View {
        ScrollView {
            VStack(spacing: PBSpacing.lg) {
                ZStack {
                    PBColors.bibleGradient
                        .opacity(0.95)

                    VStack(spacing: PBSpacing.md) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.15))
                                .frame(width: 110, height: 110)
                            Image(systemName: "lock.fill")
                                .font(.system(size: 48, weight: .heavy))
                                .foregroundStyle(PBColors.moltenGold)
                                .shadow(color: PBColors.moltenGold.opacity(0.7), radius: 16)
                        }

                        HStack(spacing: PBSpacing.xs) {
                            Image(systemName: peptide.category.icon)
                                .font(.system(size: 14, weight: .bold))
                            Text(peptide.category.rawValue)
                                .font(PBFont.labelSmall)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, PBSpacing.md)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Capsule())

                        Text(peptide.name)
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text(peptide.elevatorPitch)
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(Color.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.vertical, PBSpacing.xl)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xxl))
                .padding(.horizontal)
                .pbShadow(.goldGlow)

                // Premium feature list
                VStack(alignment: .leading, spacing: PBSpacing.md) {
                    HStack(spacing: PBSpacing.sm) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(PBColors.moltenGold)
                        Text("Inside Bible Pass")
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.moltenGold)
                    }

                    LockedFeatureRow(icon: "text.book.closed.fill", text: "Full \(peptide.name) profile & mechanism")
                    LockedFeatureRow(icon: "syringe.fill", text: "Source-backed dosing notes when available")
                    LockedFeatureRow(icon: "chart.bar.fill", text: "Evidence band, stage, and research context")
                    LockedFeatureRow(icon: "exclamationmark.triangle.fill", text: "Source-backed safety framing when available")
                    LockedFeatureRow(icon: "rectangle.stack.fill", text: "Recommended stacks & synergies")
                }
                .padding(PBSpacing.lg)
                .background(PBColors.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.xl)
                        .stroke(PBColors.moltenGold.opacity(0.4), lineWidth: 1.5)
                )
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PBSpacing.sm) {
                    Text("Premium depth stays source-backed")
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)

                    Text("Bible Pass unlocks deeper research summaries, source links, and watchlist context. Unsupported details are intentionally withheld rather than blurred in as fake certainty.")
                        .font(PBFont.bodyMedium)
                        .foregroundStyle(PBColors.textSecondary)
                }
                .padding(PBSpacing.md)
                .background(PBColors.cardDarkElevated)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                .padding(.horizontal)

                // Unlock CTA
                VStack(spacing: PBSpacing.sm) {
                    Button(action: onUnlock) {
                        HStack {
                            Image(systemName: "lock.open.fill")
                            Text("Unlock with Bible Pass")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBGoldButtonStyle())

                    Text("From $3.33/mo — cancel anytime")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textMuted)
                }
                .padding(.horizontal)

                Spacer(minLength: PBSpacing.xxl)
            }
            .padding(.top, PBSpacing.sm)
        }
        .onAppear { shimmer = true }
    }
}

struct LockedFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: PBSpacing.md) {
            ZStack {
                Circle()
                    .fill(PBColors.moltenGold.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(PBColors.moltenGold)
            }
            Text(text)
                .font(PBFont.bodyMedium)
                .foregroundStyle(PBColors.textPrimary)
            Spacer()
        }
    }
}

// MARK: - Add to Stack Sheet

struct AddToStackSheet: View {
    let peptide: Peptide
    let onSave: (ActivePeptide) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var dosage: String = ""
    @State private var frequency: String = "daily"
    @State private var route: String = "SubQ"
    @State private var reminderTime = Date()

    private var referenceDose: String {
        peptide.dosage?.typicalDose ?? ""
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PBSpacing.md) {
                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text(peptide.name)
                            .font(PBFont.sectionTitle)
                            .foregroundStyle(PBColors.textPrimary)

                        Text("Set dose and timing.")
                            .font(PBFont.bodyMedium)
                            .foregroundStyle(PBColors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Dose")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        TextField(referenceDose.isEmpty ? "Enter dose" : referenceDose, text: $dosage)
                            .font(PBFont.rounded(22, weight: .heavy))
                            .foregroundStyle(PBColors.textPrimary)
                            .padding(.horizontal, PBSpacing.md)
                            .padding(.vertical, PBSpacing.md)
                            .background(PBColors.cardDarkElevated)
                            .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Frequency")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PBSpacing.sm) {
                            ForEach(StackEntryCatalog.frequencies, id: \.key) { option in
                                StackChoiceButton(
                                    title: option.label,
                                    isSelected: frequency == option.key
                                ) {
                                    frequency = option.key
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Route")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        LazyVGrid(columns: [.init(.flexible()), .init(.flexible()), .init(.flexible())], spacing: PBSpacing.sm) {
                            ForEach(StackEntryCatalog.routes, id: \.self) { option in
                                StackChoiceButton(
                                    title: option,
                                    isSelected: route == option
                                ) {
                                    route = option
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    VStack(alignment: .leading, spacing: PBSpacing.sm) {
                        Text("Reminder")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.textPrimary)

                        DatePicker(
                            "Time",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .tint(PBColors.journeyEmerald)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .pbCard(accent: PBColors.journeyEmerald)

                    Button {
                        let active = ActivePeptide(
                            peptideID: peptide.id.uuidString,
                            peptideName: peptide.name,
                            dosage: dosage,
                            frequency: frequency,
                            route: route,
                            startDate: .now,
                            reminderHour: Calendar.current.component(.hour, from: reminderTime),
                            reminderMinute: Calendar.current.component(.minute, from: reminderTime)
                        )
                        onSave(active)
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add to Stack")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBPrimaryButtonStyle(gradient: PBColors.journeyGradient, glow: .emeraldGlow))
                }
                .padding(.horizontal)
                .padding(.top)
            }
            .background(PBColors.deepSpaceNavy)
            .navigationTitle("Add to Stack")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if dosage.isEmpty {
                    dosage = referenceDose
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(PBColors.textSecondary)
                }
            }
        }
    }
}

private struct StackChoiceButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(PBFont.labelMedium)
                .foregroundStyle(isSelected ? PBColors.deepSpaceNavy : PBColors.textPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, PBSpacing.md)
                .background(
                    RoundedRectangle(cornerRadius: PBRadius.lg)
                        .fill(isSelected ? PBColors.journeyEmerald : PBColors.cardDarkElevated)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.lg)
                        .stroke(isSelected ? PBColors.journeyEmerald : PBColors.textMuted.opacity(0.2), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toast

struct AddedToStackToast: View {
    var body: some View {
        HStack(spacing: PBSpacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(PBColors.journeyEmerald)
            Text("Added to your stack")
                .font(PBFont.labelMedium)
                .foregroundStyle(PBColors.textPrimary)
        }
        .padding(.horizontal, PBSpacing.md)
        .padding(.vertical, PBSpacing.sm + 2)
        .background(PBColors.cardDark)
        .clipShape(Capsule())
        .overlay(
            Capsule().stroke(PBColors.journeyEmerald.opacity(0.5), lineWidth: 1.5)
        )
        .pbShadow(.emeraldGlow)
    }
}

// MARK: - Detail Section

struct DetailSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            HStack(spacing: PBSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(PBColors.bibleViolet)
                Text(title)
                    .font(PBFont.labelLarge)
                    .foregroundStyle(PBColors.textPrimary)
                Spacer()
            }
            content
        }
        .pbCard(accent: PBColors.bibleViolet)
    }
}

// MARK: - Supporting Views

struct TrustSignalRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(PBFont.labelSmall)
                .foregroundStyle(PBColors.textMuted)
            Spacer()
            Text(value)
                .font(PBFont.bodySmall)
                .foregroundStyle(PBColors.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct SourceListCaption: View {
    let sources: [PeptideSource]

    var body: some View {
        if !sources.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Sources")
                    .font(PBFont.labelSmall)
                    .foregroundStyle(PBColors.textMuted)

                ForEach(Array(sources.enumerated()), id: \.offset) { _, source in
                    Text("\(source.publisher): \(source.title)")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textSecondary)
                }
            }
        }
    }
}

struct StatBadge: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                Text(value)
                    .font(PBFont.rounded(20, weight: .heavy))
            }
            .foregroundStyle(.white)
            Text(label)
                .font(PBFont.labelMicro)
                .foregroundStyle(Color.white.opacity(0.8))
        }
        .padding(.horizontal, PBSpacing.md)
        .padding(.vertical, PBSpacing.sm)
        .background(Color.white.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: PBRadius.md))
    }
}

@ViewBuilder
private func unavailableCallout(_ text: String) -> some View {
    HStack(alignment: .top, spacing: PBSpacing.sm) {
        Image(systemName: "info.circle.fill")
            .font(.system(size: 14))
            .foregroundStyle(PBColors.textMuted)
        Text(text)
            .font(PBFont.bodyMedium)
            .foregroundStyle(PBColors.textSecondary)
    }
}

struct DosageRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(PBFont.bodyMedium)
                .foregroundStyle(PBColors.textSecondary)
            Spacer()
            Text(value)
                .font(PBFont.labelMedium)
                .foregroundStyle(PBColors.textPrimary)
        }
    }
}

// FlowLayout is defined in CurrentUsageView.swift
