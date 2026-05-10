import SwiftUI
import SwiftData

// MARK: - JourneyHomeView (redesign v2)
// Implements `design-handoff/.../Phase 2 - Journey v2.html` / `JourneyV2.jsx`.
// Pre-redesign layout preserved in `JourneyHomeView.swift.bak`.
//
// Data-first: 4 dense KPI tiles above fold, 12-week bar, 7-day strip,
// today's doses as a compact list, recent logs as mono rows, plus a FAB.
// Legacy tool destinations (Diary, Injection sites, My stack, Metrics)
// remain wired via a compact "more" menu on the top bar.

struct JourneyHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<ActivePeptide> { $0.isActive == true }, sort: \ActivePeptide.startDate)
    private var activePeptides: [ActivePeptide]
    @Query(sort: \DoseLog.timestamp, order: .reverse)
    private var recentLogs: [DoseLog]

    @State private var vm = JourneyViewModel()
    @State private var selectedTool: JourneyToolDestination?
    @State private var selectedActiveID: PersistentIdentifier?
    @State private var showAddToStack = false
    @State private var showQuickLog = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                PB.Surface.bg1.ignoresSafeArea()
                scrollContent
                fab
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $selectedTool) { destination in
                switch destination {
                case .diary:          DoseLogView()
                case .injectionSites: InjectionSiteMapView()
                case .myStack:        MyStackView()
                case .metrics:        MetricsView()
                }
            }
        }
        .onAppear { vm.loadTodaysData(modelContext: modelContext) }
        .sheet(isPresented: $showQuickLog) {
            QuickLogSheet(
                activePeptides: activePeptides,
                initialSelection: selectedActivePeptide?.persistentModelID
            ) { active, site, notes in
                vm.logDose(
                    peptideID: active.peptideID,
                    peptideName: active.peptideName,
                    dose: active.dosage,
                    route: active.route,
                    site: site,
                    notes: notes,
                    modelContext: modelContext
                )
                showQuickLog = false
            }
            .presentationDetents([.medium])
        }
        .onChange(of: activePeptides.map(\.persistentModelID)) { _, ids in
            if let selectedActiveID, !ids.contains(selectedActiveID) {
                self.selectedActiveID = ids.first
            } else if selectedActiveID == nil {
                self.selectedActiveID = ids.first
            }
        }
    }

    // MARK: - Scrollable content

    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                topBar
                stackSelector
                kpiStrip
                protocolBar
                weekStrip
                dosesSection
                recentLogsSection
                Color.clear.frame(height: 110)
            }
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 1) {
                Text("— JOURNEY · \(weekLabel)").pbMicro()
                Text(activePeptideName)
                    .font(PBType.sans(18, weight: .semibold))
                    .tracking(-0.2)
                    .foregroundColor(PB.Text.primary)
            }
            Spacer()
            Menu {
                Button("Diary") { selectedTool = .diary }
                Button("Injection sites") { selectedTool = .injectionSites }
                Button("My stack") { selectedTool = .myStack }
                Button("Metrics") { selectedTool = .metrics }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .frame(width: 30, height: 30)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.sm)
                            .fill(PB.Surface.bg3)
                            .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
                    )
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    private var activePeptideName: String {
        selectedActivePeptide?.peptideName ?? "Start your tracker"
    }

    private var weekLabel: String {
        guard let active = selectedActivePeptide else { return "—" }
        let week = Calendar.current.dateComponents([.weekOfYear], from: active.startDate, to: .now).weekOfYear ?? 0
        return "W\(max(1, week + 1))"
    }

    private var selectedActivePeptide: ActivePeptide? {
        if let selectedActiveID,
           let match = activePeptides.first(where: { $0.persistentModelID == selectedActiveID }) {
            return match
        }
        return activePeptides.first
    }

    private var selectedPeptideID: String? {
        selectedActivePeptide?.peptideID
    }

    private var selectedRecentLogs: [DoseLog] {
        JourneyLogFilters.logs(for: selectedPeptideID, in: recentLogs)
    }

    private var selectedTodaysDoses: [DoseLog] {
        JourneyLogFilters.logs(for: selectedPeptideID, in: vm.todaysDoses)
    }

    @ViewBuilder
    private var stackSelector: some View {
        if activePeptides.count > 1 {
            Menu {
                ForEach(activePeptides) { peptide in
                    Button {
                        selectedActiveID = peptide.persistentModelID
                    } label: {
                        if selectedActivePeptide?.persistentModelID == peptide.persistentModelID {
                            Label(peptide.peptideName, systemImage: "checkmark")
                        } else {
                            Text(peptide.peptideName)
                        }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "square.stack.3d.up.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(PB.Accent.a300)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("TRACKING")
                            .font(PBType.mono(9, weight: .semibold))
                            .tracking(1.1)
                            .foregroundColor(PB.Text.tertiary)
                        Text(activePeptideName)
                            .font(PBType.label)
                            .foregroundColor(PB.Text.primary)
                            .lineLimit(1)
                    }
                    Spacer()
                    Text("Switch")
                        .font(PBType.mono(10, weight: .semibold))
                        .tracking(0.9)
                        .foregroundColor(PB.Surface.bg0)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(PB.Accent.a500))
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .fill(PB.Surface.bg3)
                        .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
                )
                .padding(.horizontal, PB.Space.s4)
                .padding(.bottom, 4)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 4 KPI strip

    private var kpiStrip: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 5), count: 4),
            spacing: 5
        ) {
            kpiTile(label: "Day", value: "\(currentDayNumber)", sub: "/84", valueColor: PB.Text.primary)
            kpiTile(label: "Streak", value: "\(vm.streak)", sub: "d", valueColor: PB.Semantic.ok)
            kpiTile(label: "Adherence", value: "\(adherencePct)", sub: "%", valueColor: PB.Accent.a300)
            kpiTile(label: "Dose", value: doseAmount, sub: doseUnit, valueColor: PB.Text.primary)
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 6)
    }

    private var currentDayNumber: Int {
        guard let active = selectedActivePeptide else { return 0 }
        return (Calendar.current.dateComponents([.day], from: active.startDate, to: .now).day ?? 0) + 1
    }

    private var adherencePct: Int {
        let total = selectedTodaysDoses.count
        guard total > 0 else { return 0 }
        let taken = selectedTodaysDoses.filter(\.wasTaken).count
        return Int(round(Double(taken) / Double(total) * 100))
    }

    private var doseAmount: String {
        guard let d = selectedActivePeptide?.dosage, !d.isEmpty else { return "—" }
        // Extract numeric part if possible, else show whole string.
        return d.split(separator: " ").first.map(String.init) ?? d
    }

    private var doseUnit: String {
        guard let d = selectedActivePeptide?.dosage else { return "" }
        let parts = d.split(separator: " ")
        return parts.count > 1 ? String(parts[1]) : ""
    }

    private func kpiTile(label: String, value: String, sub: String, valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label).pbMicro(color: PB.Text.tertiary)
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(PBType.mono(20, weight: .semibold))
                    .foregroundColor(valueColor)
                    .tracking(-0.4)
                Text(sub).pbMicro(color: PB.Text.tertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.sm)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.sm).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    // MARK: - Protocol bar (12 weeks)

    private var protocolBar: some View {
        let currentWeek = currentProtocolWeek
        return HStack(spacing: 2) {
            ForEach(0..<12) { i in
                RoundedRectangle(cornerRadius: 1)
                    .fill(weekColor(i, current: currentWeek))
                    .frame(height: 3)
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 6)
    }

    private var currentProtocolWeek: Int {
        guard let active = selectedActivePeptide else { return 0 }
        return Calendar.current.dateComponents([.weekOfYear], from: active.startDate, to: .now).weekOfYear ?? 0
    }

    private func weekColor(_ i: Int, current: Int) -> Color {
        if i < current { return PB.Accent.a500 }
        if i == current { return PB.Accent.a300 }
        return PB.Surface.bg4
    }

    // MARK: - 7-day strip

    private var weekStrip: some View {
        let days = weekDates()
        return VStack(alignment: .leading, spacing: 6) {
            Text("— \(weekRangeLabel(days))").pbMicro()
            HStack(spacing: 3) {
                ForEach(Array(days.enumerated()), id: \.offset) { idx, date in
                    dayCell(date: date, index: idx)
                }
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 12)
    }

    private func weekDates() -> [Date] {
        let today = Date()
        let cal = Calendar.current
        let startOfWeek = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) ?? today
        return (0..<7).compactMap { cal.date(byAdding: .day, value: $0, to: startOfWeek) }
    }

    private func weekRangeLabel(_ days: [Date]) -> String {
        guard let first = days.first, let last = days.last else { return "" }
        let fmt = DateFormatter(); fmt.dateFormat = "MMM d"
        return "\(fmt.string(from: first))–\(Calendar.current.component(.day, from: last))"
    }

    private func dayCell(date: Date, index: Int) -> some View {
        let cal = Calendar.current
        let isToday = cal.isDateInToday(date)
        let isPast = date < cal.startOfDay(for: .now)
        let hasDose = selectedRecentLogs.contains { cal.isDate($0.timestamp, inSameDayAs: date) && $0.wasTaken }
        let state: DayState = isToday ? .today : (isPast && hasDose ? .done : (isPast ? .missed : .planned))
        let labels = ["M", "T", "W", "T", "F", "S", "S"]
        return VStack(spacing: 1) {
            Text(labels[index])
                .font(PBType.mono(9))
                .tracking(0.8)
                .foregroundColor(PB.Text.quaternary)
            Text("\(cal.component(.day, from: date))")
                .font(PBType.mono(13, weight: .semibold))
                .foregroundColor(state == .planned ? PB.Text.tertiary : PB.Text.primary)
            switch state {
            case .done:
                Image(systemName: "checkmark")
                    .font(.system(size: 8, weight: .heavy))
                    .foregroundColor(PB.Semantic.ok)
            case .today:
                Circle().fill(PB.Accent.a300).frame(width: 3, height: 3)
            case .missed, .planned:
                Color.clear.frame(height: 8)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.xs)
                .fill(state.bg)
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xs)
                        .stroke(state == .today ? PB.Accent.a500 : PB.Hairline.regular, lineWidth: 1)
                )
        )
    }

    enum DayState {
        case done, today, missed, planned

        var bg: Color {
            switch self {
            case .done:    PB.Semantic.okBg
            case .today:   PB.Accent.bg
            case .missed:  PB.Surface.bg3
            case .planned: PB.Surface.bg3
            }
        }
    }

    // MARK: - Today's doses

    private var dosesSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("— DOSES").pbMicro()
                .padding(.horizontal, PB.Space.s4)

            if selectedTodaysDoses.isEmpty {
                emptyDosesCard
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(selectedTodaysDoses.enumerated()), id: \.element.persistentModelID) { idx, dose in
                        doseRow(dose: dose, isLast: idx == selectedTodaysDoses.count - 1)
                    }
                }
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .fill(PB.Surface.bg3)
                        .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
                )
                .padding(.horizontal, PB.Space.s4)
            }
        }
        .padding(.top, 14)
    }

    @ViewBuilder
    private var emptyDosesCard: some View {
        if activePeptides.isEmpty {
            Button { selectedTool = .myStack } label: {
                emptyDosesCardContent
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add your first peptide")
        } else {
            emptyDosesCardContent
        }
    }

    private var emptyDosesCardContent: some View {
        HStack(spacing: 12) {
            Image(systemName: activePeptides.isEmpty ? "plus.circle" : "checkmark.circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 34, height: 34)
                .background(Circle().fill(PB.Accent.bg))
            VStack(alignment: .leading, spacing: 2) {
                Text(activePeptides.isEmpty ? "Add your first peptide" : "No logs today")
                    .font(PBType.sans(14, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(activePeptides.isEmpty ? "Build your tracker in one tap." : "Tap + when you take a dose.")
                    .font(PBType.sans(12))
                    .foregroundColor(PB.Text.tertiary)
                    .lineLimit(1)
            }
            Spacer()
            if activePeptides.isEmpty {
                Text("ADD")
                    .font(PBType.mono(10, weight: .semibold))
                    .tracking(1.0)
                    .foregroundColor(PB.Surface.bg0)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(PB.Accent.a500))
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
        .padding(.horizontal, PB.Space.s4)
    }

    private func doseRow(dose: DoseLog, isLast: Bool) -> some View {
        let cal = Calendar.current
        let isDone = dose.wasTaken
        let dayLabel = dose.timestamp.formatted(.dateTime.weekday(.abbreviated))
        let timeLabel = String(format: "%02d:%02d", cal.component(.hour, from: dose.timestamp), cal.component(.minute, from: dose.timestamp))
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(dayLabel).font(PBType.mono(11, weight: .semibold)).foregroundColor(PB.Text.primary)
                Text(timeLabel).font(PBType.mono(9)).foregroundColor(PB.Text.quaternary)
            }
            .frame(width: 38, alignment: .leading)
            Text(dose.doseAmount.isEmpty ? "—" : dose.doseAmount)
                .font(PBType.mono(13, weight: .semibold))
                .foregroundColor(isDone ? PB.Text.primary : PB.Accent.a300)
                .frame(width: 50, alignment: .leading)
            Text(dose.injectionSite ?? dose.route)
                .font(PBType.sans(11.5))
                .foregroundColor(PB.Text.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if isDone {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .heavy)).foregroundColor(PB.Semantic.ok)
            } else if cal.isDateInToday(dose.timestamp) {
                Button("Log") { vm.markTaken(dose, modelContext: modelContext) }
                    .font(PBType.mono(10, weight: .semibold))
                    .tracking(1.0)
                    .textCase(.uppercase)
                    .foregroundColor(PB.Surface.bg0)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Capsule().fill(PB.Accent.a500))
                    .buttonStyle(.plain)
            } else {
                Text("Planned").pbMicro()
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 8)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    // MARK: - Recent logs (compact mono list)

    private var recentLogsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("— RECENT LOGS").pbMicro()
                .padding(.horizontal, PB.Space.s4)

            VStack(spacing: 0) {
                if selectedRecentLogs.isEmpty {
                    emptyRecentLogRow
                } else {
                    ForEach(Array(selectedRecentLogs.prefix(6).enumerated()), id: \.element.persistentModelID) { idx, log in
                        logRow(log: log, isLast: idx == min(5, selectedRecentLogs.count - 1))
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(PB.Surface.bg3)
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
            )
            .padding(.horizontal, PB.Space.s4)
        }
        .padding(.top, 14)
    }

    private func logRow(log: DoseLog, isLast: Bool) -> some View {
        HStack(spacing: 8) {
            Text(weekDayLabel(log.timestamp))
                .font(PBType.mono(10))
                .foregroundColor(PB.Text.tertiary)
                .frame(width: 60, alignment: .leading)
            Text(log.peptideName.isEmpty ? "Dose" : log.peptideName)
                .font(PBType.mono(10, weight: .semibold))
                .foregroundColor(PB.Text.primary)
                .frame(width: 86, alignment: .leading)
                .lineLimit(1)
            Text("\(log.doseAmount.isEmpty ? "—" : log.doseAmount) \(log.route)\(log.injectionSite.map { " · \($0)" } ?? "")")
                .font(PBType.sans(11.5))
                .foregroundColor(PB.Text.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .lineLimit(1)
            // TODO: delta badge once we compute per-metric deltas.
        }
        .padding(.horizontal, 10).padding(.vertical, 7)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    private func weekDayLabel(_ date: Date) -> String {
        let week = (Calendar.current.dateComponents([.weekOfYear], from: selectedActivePeptide?.startDate ?? date, to: date).weekOfYear ?? 0) + 1
        return "W\(max(1, week)) · \(date.formatted(.dateTime.weekday(.abbreviated)))"
    }

    private var emptyRecentLogRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "tray")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(PB.Text.tertiary)
            Text("No logs for \(activePeptideName) yet")
                .font(PBType.sans(12))
                .foregroundColor(PB.Text.secondary)
                .lineLimit(1)
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
    }

    // MARK: - FAB

    @ViewBuilder
    private var fab: some View {
        if !activePeptides.isEmpty {
            Button {
                showQuickLog = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundColor(PB.Surface.bg0)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(PB.Accent.a500))
                    .shadow(color: .black.opacity(0.35), radius: 8, y: 4)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Log dose")
            .padding(.trailing, 18)
            .padding(.bottom, 92)
        }
    }
}

// MARK: - JourneyToolDestination (preserved from legacy)

enum JourneyToolDestination: Hashable, Identifiable {
    case diary
    case injectionSites
    case myStack
    case metrics

    var id: Self { self }
}

private struct QuickLogSheet: View {
    let activePeptides: [ActivePeptide]
    let initialSelection: PersistentIdentifier?
    let onSave: (ActivePeptide, String?, String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedID: PersistentIdentifier?
    @State private var site = ""
    @State private var notes = ""

    private var selectedPeptide: ActivePeptide? {
        if let selectedID,
           let match = activePeptides.first(where: { $0.persistentModelID == selectedID }) {
            return match
        }
        return activePeptides.first
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: PB.Space.s4) {
                Text("Log today")
                    .font(PBType.sans(26, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text("A personal tracker entry, not medical guidance.")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)

                if activePeptides.count > 1 {
                    Picker("Peptide", selection: selectedBinding) {
                        ForEach(activePeptides) { peptide in
                            Text(peptide.peptideName).tag(Optional(peptide.persistentModelID))
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(PB.Accent.a300)
                } else if let selectedPeptide {
                    Text(selectedPeptide.peptideName)
                        .font(PBType.title3)
                        .foregroundColor(PB.Text.primary)
                }

                TextField("Site or context (optional)", text: $site)
                    .textFieldStyle(.roundedBorder)

                TextField("Note (optional)", text: $notes)
                    .textFieldStyle(.roundedBorder)

                Spacer()

                Button {
                    guard let selectedPeptide else { return }
                    onSave(
                        selectedPeptide,
                        site.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : site,
                        notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes
                    )
                } label: {
                    Text("Save log")
                }
                .buttonStyle(PBSolidButtonStyle(tone: .accent))
            }
            .padding(PB.Space.s4)
            .background(PB.Surface.bg1.ignoresSafeArea())
            .onAppear {
                selectedID = initialSelection ?? activePeptides.first?.persistentModelID
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(PB.Text.secondary)
                }
            }
        }
    }

    private var selectedBinding: Binding<PersistentIdentifier?> {
        Binding(
            get: { selectedID ?? activePeptides.first?.persistentModelID },
            set: { selectedID = $0 }
        )
    }
}
