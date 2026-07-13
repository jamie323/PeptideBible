import SwiftUI
import SwiftData

struct JourneyScheduleSummary {
    let frequency: String

    var isWeekly: Bool {
        let lower = frequency.lowercased()
        return lower.contains("week") || lower == "weekly"
    }

    var streakLabel: String {
        isWeekly ? "Weekly streak" : "Daily streak"
    }

    var streakUnit: String {
        isWeekly ? "wk" : "d"
    }

    func streak(from logs: [DoseLog], endingAt date: Date = .now, calendar: Calendar = .current) -> Int {
        let takenLogs = logs.filter(\.wasTaken)
        guard !takenLogs.isEmpty else { return 0 }

        if isWeekly {
            return weeklyStreak(from: takenLogs, endingAt: date, calendar: calendar)
        }

        return dailyStreak(from: takenLogs, endingAt: date, calendar: calendar)
    }

    private func dailyStreak(from logs: [DoseLog], endingAt date: Date, calendar: Calendar) -> Int {
        var streak = 0
        var checkDate = calendar.startOfDay(for: date)

        for _ in 0..<365 {
            let hasLog = logs.contains { calendar.isDate($0.timestamp, inSameDayAs: checkDate) }
            if hasLog {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate) ?? checkDate
            } else {
                break
            }
        }

        return streak
    }

    private func weeklyStreak(from logs: [DoseLog], endingAt date: Date, calendar: Calendar) -> Int {
        var streak = 0
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        var weekStart = calendar.date(from: components) ?? calendar.startOfDay(for: date)

        for _ in 0..<104 {
            let nextWeek = calendar.date(byAdding: .weekOfYear, value: 1, to: weekStart) ?? weekStart
            let hasLog = logs.contains { $0.timestamp >= weekStart && $0.timestamp < nextWeek }
            if hasLog {
                streak += 1
                weekStart = calendar.date(byAdding: .weekOfYear, value: -1, to: weekStart) ?? weekStart
            } else {
                break
            }
        }

        return streak
    }
}

enum SupplementTrackerHomeState: Equatable {
    case firstUse
    case historyOnly
    case activeWithDueDoses
    case activeNoDoses
}

struct SupplementTrackerHomePresentation: Equatable {
    let state: SupplementTrackerHomeState
    let title: String
    let subtitle: String
    let primaryActionTitle: String
    let showsFirstUseBenefits: Bool
    let showsDateNavigator: Bool
    let showsTodayDashboard: Bool
    let showsActivePlans: Bool
    let showsCalendarPreview: Bool
    let showsRecentNotes: Bool

    static func make(
        activePlanCount: Int,
        scheduledDoseCount: Int,
        dueTodayCount: Int,
        logCount: Int,
        noteCount: Int
    ) -> SupplementTrackerHomePresentation {
        if activePlanCount == 0, scheduledDoseCount == 0, logCount == 0, noteCount == 0 {
            return SupplementTrackerHomePresentation(
                state: .firstUse,
                title: "Tracker",
                subtitle: "Create one plan. Your diary fills itself.",
                primaryActionTitle: "Create your first plan",
                showsFirstUseBenefits: true,
                showsDateNavigator: false,
                showsTodayDashboard: false,
                showsActivePlans: false,
                showsCalendarPreview: false,
                showsRecentNotes: false
            )
        }

        if activePlanCount == 0, scheduledDoseCount == 0 {
            return SupplementTrackerHomePresentation(
                state: .historyOnly,
                title: "Today",
                subtitle: "Create a recurring plan to automate your diary.",
                primaryActionTitle: "Add plan",
                showsFirstUseBenefits: false,
                showsDateNavigator: true,
                showsTodayDashboard: true,
                showsActivePlans: false,
                showsCalendarPreview: true,
                showsRecentNotes: noteCount > 0
            )
        }

        return SupplementTrackerHomePresentation(
            state: dueTodayCount > 0 ? .activeWithDueDoses : .activeNoDoses,
            title: "Today",
            subtitle: dueTodayCount > 0 ? "\(dueTodayCount) due today" : "No doses due today",
            primaryActionTitle: "Add plan",
            showsFirstUseBenefits: false,
            showsDateNavigator: true,
            showsTodayDashboard: true,
            showsActivePlans: activePlanCount > 0,
            showsCalendarPreview: true,
            showsRecentNotes: noteCount > 0
        )
    }
}

enum TrackerAddAction: CaseIterable, Identifiable {
    case recurringPlan
    case oneOffDose
    case diaryNote

    var id: Self { self }

    var title: String {
        switch self {
        case .recurringPlan: "Create recurring plan"
        case .oneOffDose: "Log one-off dose"
        case .diaryNote: "Add diary note"
        }
    }

    var detail: String {
        switch self {
        case .recurringPlan: "Set up supplements, TRT, peptides, medicines, or custom items once."
        case .oneOffDose: "For something you already took once."
        case .diaryNote: "Track side effects, appetite, sleep, training, or mood."
        }
    }

    var icon: String {
        switch self {
        case .recurringPlan: "calendar.badge.clock"
        case .oneOffDose: "checkmark.circle.fill"
        case .diaryNote: "square.and.pencil"
        }
    }
}

private enum TrackerItemSource: String, CaseIterable, Identifiable {
    case catalog = "Dex peptide"
    case manual = "Enter manually"

    var id: String { rawValue }
}

private struct TrackerPlanTemplate: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let tint: Color
    let itemType: TrackableItemType
    let itemSource: TrackerItemSource
    let dexSlug: String?
    let name: String
    let doseAmount: String
    let doseUnit: String
    let route: String
    let scheduleType: DoseScheduleType
    let intervalDays: Int
    let selectedWeekdays: Set<Int>
    let reminderHour: Int
    let reminderMinute: Int

    static let popular: [TrackerPlanTemplate] = [
        TrackerPlanTemplate(
            id: "semaglutide",
            title: "Semaglutide",
            subtitle: "Weight management",
            icon: "pills.fill",
            tint: PB.Tracker.electricBlue,
            itemType: .peptide,
            itemSource: .catalog,
            dexSlug: "semaglutide",
            name: "Semaglutide",
            doseAmount: "",
            doseUnit: "mg",
            route: "SC injection",
            scheduleType: .weekly,
            intervalDays: 7,
            selectedWeekdays: [2],
            reminderHour: 8,
            reminderMinute: 0
        ),
        TrackerPlanTemplate(
            id: "trt",
            title: "TRT",
            subtitle: "Hormone support",
            icon: "syringe.fill",
            tint: PB.Tracker.green,
            itemType: .trtHormone,
            itemSource: .manual,
            dexSlug: nil,
            name: "Testosterone",
            doseAmount: "",
            doseUnit: "ml",
            route: "IM injection",
            scheduleType: .everyNDays,
            intervalDays: 3,
            selectedWeekdays: [2],
            reminderHour: 9,
            reminderMinute: 0
        ),
        TrackerPlanTemplate(
            id: "vitamins",
            title: "Vitamins",
            subtitle: "Daily health",
            icon: "cross.vial.fill",
            tint: Color(hex: 0xFF9F1C),
            itemType: .supplement,
            itemSource: .manual,
            dexSlug: nil,
            name: "Vitamin D3",
            doseAmount: "",
            doseUnit: "IU",
            route: "Oral",
            scheduleType: .daily,
            intervalDays: 1,
            selectedWeekdays: [2],
            reminderHour: 9,
            reminderMinute: 0
        )
    ]
}

// MARK: - JourneyHomeView (redesign v2)
// Implements `design-handoff/.../Phase 2 - Journey v2.html` / `JourneyV2.jsx`.
// Data-first: 4 dense KPI tiles above fold, 12-week personal-log bar, 7-day strip,
// today's entries as a compact list, recent logs as mono rows, plus a FAB.
// Legacy tool destinations (Diary, Injection sites, tracker list, Metrics)
// remain wired via a compact "more" menu on the top bar.

struct JourneyHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<ActivePeptide> { $0.isActive == true }, sort: \ActivePeptide.startDate)
    private var activePeptides: [ActivePeptide]
    @Query(sort: \DoseLog.timestamp, order: .reverse)
    private var recentLogs: [DoseLog]
    @Query(sort: \DiaryNote.timestamp, order: .reverse)
    private var diaryNotes: [DiaryNote]
    @Query(sort: \DosePlan.createdAt, order: .reverse)
    private var dosePlans: [DosePlan]
    @Query(sort: \ScheduledDoseEntry.scheduledAt)
    private var scheduledEntries: [ScheduledDoseEntry]

    @State private var vm = JourneyViewModel()
    @State private var selectedTool: JourneyToolDestination?
    @State private var selectedActiveID: PersistentIdentifier?
    @State private var showAddToStack = false
    @State private var showQuickLog = false
    @State private var showDiaryNote = false
    @State private var showPlanWizard = false
    @State private var showAddActionSheet = false
    @State private var selectedPlanTemplate: TrackerPlanTemplate?
    @State private var quickLogDate: Date = .now
    @State private var editingLog: DoseLog?
    @State private var editingDiaryNote: DiaryNote?
    @State private var deletingDiaryNote: DiaryNote?
    @State private var editingPlan: DosePlan?
    @State private var noteEntry: ScheduledDoseEntry?
    @State private var missingPlanMessage: String?
    @State private var subscriptionService = SubscriptionService.shared
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [PB.Tracker.navyTop, PB.Surface.bg1, PB.Surface.bg0],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                scrollContent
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
                initialSelection: selectedActivePeptide?.persistentModelID,
                initialDate: quickLogDate
            ) { itemID, itemName, dose, route, logDate, site, notes in
                vm.logDose(
                    peptideID: itemID,
                    peptideName: itemName,
                    dose: dose,
                    route: route,
                    site: site,
                    notes: notes,
                    at: logDate,
                    modelContext: modelContext
                )
                vm.selectedDate = logDate
                vm.loadTodaysData(modelContext: modelContext)
                showQuickLog = false
            }
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showDiaryNote) {
            DiaryNoteSheet(initialDate: vm.selectedDate) { noteDate, note, weight, weightUnit, mood, energy, sleep, sideEffects, workout, goalProgress, appetite in
                JourneyStore.recordDiaryNote(
                    at: noteDate,
                    note: note,
                    weight: weight,
                    weightUnit: weightUnit,
                    mood: mood,
                    energy: energy,
                    sleepQuality: sleep,
                    sideEffects: sideEffects,
                    workout: workout,
                    goalProgress: goalProgress,
                    appetite: appetite,
                    modelContext: modelContext
                )
                vm.selectedDate = noteDate
                showDiaryNote = false
            }
            .presentationDetents([.large])
        }
        .sheet(item: $editingDiaryNote) { diaryNote in
            DiaryNoteSheet(initialDate: diaryNote.timestamp, noteToEdit: diaryNote) { noteDate, note, weight, weightUnit, mood, energy, sleep, sideEffects, workout, goalProgress, appetite in
                JourneyStore.updateDiaryNote(
                    diaryNote,
                    at: noteDate,
                    note: note,
                    weight: weight,
                    weightUnit: weightUnit,
                    mood: mood,
                    energy: energy,
                    sleepQuality: sleep,
                    sideEffects: sideEffects,
                    workout: workout,
                    goalProgress: goalProgress,
                    appetite: appetite,
                    modelContext: modelContext
                )
                vm.selectedDate = noteDate
                editingDiaryNote = nil
            }
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showPlanWizard, onDismiss: {
            selectedPlanTemplate = nil
        }) {
            SupplementPlanWizardView(initialTemplate: selectedPlanTemplate) { item, plan in
                persistTrackerPlan(item: item, plan: plan)
                showPlanWizard = false
            }
            .id(selectedPlanTemplate?.id ?? "blank-plan")
            .presentationDetents([.large])
        }
        .sheet(isPresented: $showAddActionSheet) {
            TrackerAddActionSheet { action in
                showAddActionSheet = false
                handleTrackerAddAction(action)
            }
            .presentationDetents([.medium])
        }
        .sheet(item: $editingLog) { editingLog in
            EditLogSheet(
                log: editingLog,
                activePeptides: activePeptides
            ) { active, dose, route, logDate, site, notes in
                vm.updateDoseLog(
                    editingLog,
                    active: active,
                    dose: dose,
                    route: route,
                    site: site,
                    notes: notes,
                    at: logDate,
                    modelContext: modelContext
                )
                self.editingLog = nil
            } onDelete: {
                vm.deleteDoseLog(editingLog, modelContext: modelContext)
                self.editingLog = nil
            }
            .presentationDetents([.large])
        }
        .sheet(item: $editingPlan) { plan in
            EditDosePlanSheet(plan: plan) {
                editingPlan = nil
                Task { @MainActor in
                    if plan.notificationEnabled && plan.status == .active {
                        let granted = await NotificationService.shared.requestPermission()
                        plan.notificationEnabled = granted
                    }
                    _ = JourneyStore.regenerateScheduledEntries(for: plan, modelContext: modelContext)
                }
            }
            .presentationDetents([.large])
        }
        .sheet(item: $noteEntry) { entry in
            ScheduledEntryNoteSheet(entry: entry) { note in
                JourneyStore.updateScheduledEntryNote(entry, note: note, modelContext: modelContext)
                noteEntry = nil
            }
            .presentationDetents([.medium])
        }
        .onChange(of: vm.selectedDate) {
            vm.loadTodaysData(modelContext: modelContext)
        }
        .onChange(of: activePeptides.map(\.persistentModelID)) { _, ids in
            if let selectedActiveID, !ids.contains(selectedActiveID) {
                self.selectedActiveID = ids.first
            } else if selectedActiveID == nil {
                self.selectedActiveID = ids.first
            }
        }
        .confirmationDialog("Delete diary note?", isPresented: deleteNoteConfirmationBinding, titleVisibility: .visible) {
            Button("Delete Note", role: .destructive) {
                if let deletingDiaryNote {
                    JourneyStore.deleteDiaryNote(deletingDiaryNote, modelContext: modelContext)
                }
                deletingDiaryNote = nil
            }
            Button("Cancel", role: .cancel) {
                deletingDiaryNote = nil
            }
        } message: {
            Text("This removes the note from your diary. Dose logs and planned doses stay unchanged.")
        }
        .alert("No plan found", isPresented: missingPlanAlertBinding) {
            Button("Create plan") {
                missingPlanMessage = nil
                showPlanWizard = true
            }
            Button("OK", role: .cancel) {
                missingPlanMessage = nil
            }
        } message: {
            Text(missingPlanMessage ?? "This diary entry is not connected to an active plan.")
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    // MARK: - Scrollable content

    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                if !subscriptionService.hasPremiumAccess {
                    trackerPremiumLockedScreen
                } else if homePresentation.state == .firstUse {
                    firstUseTrackerScreen
                } else {
                    trackerHeader
                    trackerToolStrip
                    if homePresentation.showsTodayDashboard {
                        todayPlanDashboard
                    }
                    if homePresentation.showsActivePlans {
                        activePlansSection
                    }
                    if homePresentation.showsCalendarPreview {
                        calendarDiarySection
                    }
                }
                Color.clear.frame(height: 110)
            }
        }
        .scrollIndicators(.hidden)
    }

    private var trackerPremiumLockedScreen: some View {
        VStack(alignment: .leading, spacing: 18) {
            trackerHeader

            VStack(alignment: .center, spacing: 14) {
                ZStack {
                    Circle()
                        .fill(PB.Tracker.electricBlue.opacity(0.16))
                        .frame(width: 86, height: 86)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundColor(PB.Tracker.electricBlue)
                }

                VStack(spacing: 7) {
                    Text("Tracker logs are premium")
                        .font(PBType.sans(23, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                    Text("Create plans, scheduled reminders, dose logs, and diary notes with Peptide Pass.")
                        .font(PBType.sans(14))
                        .foregroundColor(PB.Text.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    showPaywall = true
                } label: {
                    Text("Unlock Peptide Pass")
                        .font(PBType.sans(15, weight: .heavy))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(RoundedRectangle(cornerRadius: PB.Radius.button).fill(PB.Tracker.electricBlue))
                }
                .buttonStyle(.plain)

                Text("Reminder logs only. Follow clinician guidance where applicable.")
                    .font(PBType.sans(11, weight: .semibold))
                    .foregroundColor(PB.Text.tertiary)
                    .multilineTextAlignment(.center)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.modal)
                    .fill(PB.Tracker.cardBlue.opacity(0.95))
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.modal).stroke(Color.white.opacity(0.08), lineWidth: 1))
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }

    private var missingPlanAlertBinding: Binding<Bool> {
        Binding(
            get: { missingPlanMessage != nil },
            set: { isPresented in
                if !isPresented {
                    missingPlanMessage = nil
                }
            }
        )
    }

    // MARK: - Top bar

    private var trackerHeader: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Tracker")
                    .font(PBType.sans(24, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                Text("Plans feed your diary automatically.")
                    .font(PBType.sans(13))
                    .foregroundColor(PB.Text.secondary)
            }
            Spacer()
            if subscriptionService.hasPremiumAccess {
                Button {
                    showAddActionSheet = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(PB.Tracker.electricBlue))
                        .shadow(color: PB.Tracker.electricBlue.opacity(0.35), radius: 14, y: 6)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add tracker item")
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 16)
        .padding(.bottom, 8)
    }

    private var trackerToolStrip: some View {
        HStack(spacing: 8) {
            quickToolCard(title: "Diary", subtitle: "Calendar", icon: "calendar", tint: PB.Tracker.electricBlue) {
                selectedTool = .diary
            }
            quickToolCard(title: "Sites", subtitle: "Rotation", icon: "mappin.and.ellipse", tint: PB.Accent.a300) {
                selectedTool = .injectionSites
            }
            quickToolCard(title: "Metrics", subtitle: "Trends", icon: "chart.line.uptrend.xyaxis", tint: PB.Tracker.green) {
                selectedTool = .metrics
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
        .padding(.horizontal, PB.Space.s4)
        .padding(.bottom, 10)
    }

    private var homePresentation: SupplementTrackerHomePresentation {
        SupplementTrackerHomePresentation.make(
            activePlanCount: activeDosePlans.count,
            scheduledDoseCount: scheduledEntries.count,
            dueTodayCount: selectedScheduledEntries.filter { $0.status == .planned }.count,
            logCount: recentLogs.count,
            noteCount: diaryNotes.count
        )
    }

    private var activePeptideName: String {
        selectedActivePeptide?.peptideName ?? "Your Tracker"
    }

    private var weekLabel: String {
        guard let active = selectedActivePeptide else { return "—" }
        let week = Calendar.current.dateComponents([.weekOfYear], from: active.startDate, to: vm.selectedDate).weekOfYear ?? 0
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

    private var selectedSourcePeptide: Peptide? {
        selectedActivePeptide.flatMap(sourcePeptide(for:))
    }

    private var selectedScheduleFrequency: String {
        guard let active = selectedActivePeptide else { return "daily" }
        return StackEntryCatalog.effectiveFrequency(
            savedFrequency: active.frequency,
            sourceFrequency: selectedSourcePeptide?.dosage?.frequency
        )
    }

    private var selectedRecentLogs: [DoseLog] {
        recentLogs
    }

    private var selectedTodaysDoses: [DoseLog] {
        vm.todaysDoses
    }

    private var activeDosePlans: [DosePlan] {
        dosePlans.filter { $0.status != .archived }
    }

    private var selectedScheduledEntries: [ScheduledDoseEntry] {
        scheduledEntries.filter { Calendar.current.isDate($0.scheduledAt, inSameDayAs: vm.selectedDate) }
    }

    private var selectedPlannedEntries: [ScheduledDoseEntry] {
        selectedScheduledEntries.filter { $0.status == .planned && !isPlanPaused(for: $0) }
    }

    private var selectedCompletedEntries: [ScheduledDoseEntry] {
        selectedScheduledEntries.filter { $0.status == .completed }
    }

    private var upcomingScheduledEntries: [ScheduledDoseEntry] {
        scheduledEntries.filter { $0.scheduledAt >= Date.now && $0.status == .planned && !isPlanPaused(for: $0) }
    }

    private func plan(for entry: ScheduledDoseEntry) -> DosePlan? {
        dosePlans.first { $0.planID == entry.planID }
    }

    private func isPlanPaused(for entry: ScheduledDoseEntry) -> Bool {
        plan(for: entry)?.status == .paused
    }

    private func canActOnScheduledEntry(_ entry: ScheduledDoseEntry) -> Bool {
        JourneyStore.canActOnScheduledEntry(entry, modelContext: modelContext)
    }

    private func inactiveDoseActionLabel(for entry: ScheduledDoseEntry) -> String {
        if isPlanPaused(for: entry) { return "Paused" }
        if Calendar.current.isDate(entry.scheduledAt, inSameDayAs: Date.now) { return "Not due" }
        return entry.scheduledAt > Date.now ? "Upcoming" : "Past due"
    }

    private var selectedDiaryNotes: [DiaryNote] {
        diaryNotes.filter { Calendar.current.isDate($0.timestamp, inSameDayAs: vm.selectedDate) }
    }

    private var deleteNoteConfirmationBinding: Binding<Bool> {
        Binding(
            get: { deletingDiaryNote != nil },
            set: { isPresented in
                if !isPresented {
                    deletingDiaryNote = nil
                }
            }
        )
    }

    private var firstUseTrackerScreen: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("Tracker")
                        .font(PBType.sans(30, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.74)
                    Text("Build a plan. Stay consistent.")
                        .font(PBType.sans(17, weight: .semibold))
                        .foregroundColor(PB.Text.secondary)
                }
                Spacer()
                Menu {
                    Button("Diary") { selectedTool = .diary }
                    Button("Injection sites") { selectedTool = .injectionSites }
                    Button("Tracker list") { selectedTool = .myStack }
                    Button("Metrics") { selectedTool = .metrics }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
                        .frame(width: 50, height: 50)
                        .background(Circle().fill(PB.Surface.bg3.opacity(0.78)))
                        .overlay(Circle().stroke(PB.Hairline.strong, lineWidth: 1))
                }
                .accessibilityLabel("Tracker menu")
            }

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(PB.Tracker.electricBlue.opacity(0.14))
                        .frame(width: 170, height: 170)
                    Image(systemName: "list.clipboard.fill")
                        .font(.system(size: 78, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, PB.Tracker.softBlue],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: PB.Tracker.electricBlue.opacity(0.45), radius: 22, y: 10)
                    Image(systemName: "pills.fill")
                        .font(.system(size: 30, weight: .heavy))
                        .foregroundColor(.white)
                        .frame(width: 58, height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.button)
                                .fill(LinearGradient(colors: [PB.Tracker.electricBlue, Color(hex: 0x0B5FD7)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        )
                        .offset(x: 62, y: 44)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 16)

                VStack(spacing: 10) {
                    Text("No plan yet")
                        .font(PBType.sans(30, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                    Text("Create a plan to track supplements, medicines, TRT, peptides, or anything custom.")
                        .font(PBType.sans(16))
                        .foregroundColor(PB.Text.secondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Button {
                    openPlanWizard()
                } label: {
                    Text("Create your plan")
                        .font(PBType.sans(17, weight: .heavy))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(RoundedRectangle(cornerRadius: PB.Radius.lg).fill(PB.Tracker.electricBlue))
                        .shadow(color: PB.Tracker.electricBlue.opacity(0.35), radius: 18, y: 8)
                }
                .buttonStyle(.plain)

                Button {
                    showQuickLog = true
                } label: {
                    Text("Or log something manually")
                        .font(PBType.sans(15, weight: .semibold))
                        .foregroundColor(PB.Tracker.electricBlue)
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.sheet)
                    .fill(
                        LinearGradient(
                            colors: [PB.Surface.bg3.opacity(0.78), PB.Tracker.navyTop.opacity(0.82)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.sheet).stroke(Color.white.opacity(0.08), lineWidth: 1))
            )

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Popular plans to get started")
                        .font(PBType.sans(18, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                    Spacer()
                    Button("View all") {
                        openPlanWizard()
                    }
                    .font(PBType.sans(14, weight: .heavy))
                    .foregroundColor(PB.Tracker.electricBlue)
                    .buttonStyle(.plain)
                }

                VStack(spacing: 10) {
                    ForEach(TrackerPlanTemplate.popular) { template in
                        popularPlanCard(template)
                    }
                }
            }

            VStack(spacing: 8) {
                firstUseBenefit(icon: "clock", title: "Set it once", detail: "Create the schedule once and the diary fills itself.")
                firstUseBenefit(icon: "checkmark.circle", title: "Stay consistent", detail: "Reminder logs help you keep track without checking the app all day.")
                firstUseBenefit(icon: "chart.line.uptrend.xyaxis", title: "Track progress", detail: "Review notes, sites, and trends when you need more context.")
            }
            .dynamicTypeSize(...DynamicTypeSize.large)

            Text("Reminder logs only. Follow clinician guidance where applicable.")
                .font(PBType.sans(11))
                .foregroundColor(PB.Text.tertiary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(PB.Space.s4)
        .padding(.top, 18)
        .background(
            LinearGradient(
                colors: [PB.Tracker.navyTop, PB.Tracker.navyBottom, PB.Surface.bg1],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    private func popularPlanCard(_ template: TrackerPlanTemplate) -> some View {
        Button {
            openPlanWizard(template: template)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: template.icon)
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundColor(template.tint)
                    .frame(width: 46, height: 46)
                    .background(
                        RoundedRectangle(cornerRadius: PB.Radius.md)
                            .fill(template.tint.opacity(0.16))
                    )
                VStack(alignment: .leading, spacing: 4) {
                    Text(template.title)
                        .font(PBType.sans(16, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                        .allowsTightening(true)
                    Text(template.subtitle)
                        .font(PBType.sans(13))
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.72)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .frame(maxWidth: .infinity, minHeight: 88, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.lg)
                    .fill(PB.Surface.bg3.opacity(0.82))
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.strong, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.medium)
    }

    private func quickToolCard(title: String, subtitle: String, icon: String, tint: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundColor(tint)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(tint.opacity(0.16)))
                Text(title)
                    .font(PBType.sans(12.5, weight: .heavy, relativeTo: .caption))
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .allowsTightening(true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.lg)
                    .fill(PB.Surface.bg3.opacity(0.78))
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.strong, lineWidth: 1))
            )
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityLabel(subtitle.isEmpty ? title : "\(title), \(subtitle)")
    }

    private func firstUseBenefit(icon: String, title: String, detail: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .heavy))
                .foregroundColor(PB.Tracker.electricBlue)
                .frame(width: 30, height: 30)
                .background(Circle().fill(PB.Tracker.electricBlue.opacity(0.14)))
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(PBType.sans(13.5, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text(detail)
                    .font(PBType.sans(11.5))
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.84)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(10)
        .dynamicTypeSize(...DynamicTypeSize.medium)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.button)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.button).stroke(PB.Hairline.strong, lineWidth: 1))
        )
    }

    private var recurringPlanPrompt: some View {
        Button {
            showPlanWizard = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundColor(PB.Accent.a300)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(PB.Accent.bg))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Automate your diary")
                        .font(PBType.sans(14, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                    Text("Create a recurring plan instead of logging the same item manually.")
                        .font(PBType.sans(12))
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(PB.Text.tertiary)
            }
        }
        .buttonStyle(.plain)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 10)
    }

    private func handleTrackerAddAction(_ action: TrackerAddAction) {
        switch action {
        case .recurringPlan:
            selectedPlanTemplate = nil
            showPlanWizard = true
        case .oneOffDose:
            quickLogDate = vm.selectedDate
            showQuickLog = true
        case .diaryNote:
            showDiaryNote = true
        }
    }

    private func openPlanWizard(template: TrackerPlanTemplate? = nil) {
        selectedPlanTemplate = template
        showPlanWizard = true
    }

    private func persistTrackerPlan(item: TrackableItem, plan: DosePlan) {
        modelContext.insert(item)
        modelContext.insert(plan)
        do {
            try modelContext.save()
        } catch {
            print("Tracker plan pre-save failed: \(error)")
        }

        let entries = JourneyStore.regenerateScheduledEntries(for: plan, modelContext: modelContext)
        if let todayEntry = entries.first(where: { Calendar.current.isDate($0.scheduledAt, inSameDayAs: Date.now) }) {
            vm.selectedDate = todayEntry.scheduledAt
        } else if let firstEntry = entries.first {
            vm.selectedDate = firstEntry.scheduledAt
        } else {
            vm.selectedDate = plan.startDate
        }
        vm.loadTodaysData(modelContext: modelContext)
    }

    private var todayPlanDashboard: some View {
        VStack(alignment: .leading, spacing: 12) {
            todaySummaryCard
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 10)
    }

    private var todaySummaryCard: some View {
        let total = selectedScheduledEntries.count
        let completed = selectedCompletedEntries.count
        let due = selectedPlannedEntries.count
        let next = selectedPlannedEntries.first ?? upcomingScheduledEntries.first
        let progress = total == 0 ? 0 : CGFloat(completed) / CGFloat(max(total, 1))
        let isComplete = total > 0 && due == 0

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 5) {
                        Text(Calendar.current.isDateInToday(vm.selectedDate) ? "Today" : vm.selectedDate.formatted(.dateTime.weekday(.wide)))
                            .font(PBType.sans(16, weight: .heavy))
                            .foregroundColor(PB.Text.primary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                        Text("· \(vm.selectedDate.formatted(.dateTime.day().month(.wide).year()))")
                            .font(PBType.sans(13, weight: .semibold))
                            .foregroundColor(PB.Text.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.78)
                    }
                    Text(isComplete ? "All doses completed" : due > 0 ? "\(due) scheduled dose\(due == 1 ? "" : "s") remaining" : "No plan items due")
                        .font(PBType.sans(13))
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
                Spacer()
                Button("Edit plans") {
                    if let first = activeDosePlans.first {
                        editingPlan = first
                    } else {
                        showPlanWizard = true
                    }
                }
                .font(PBType.sans(11.5, weight: .heavy, relativeTo: .caption))
                .foregroundColor(PB.Tracker.softBlue)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .buttonStyle(.plain)
            }

            HStack(spacing: 11) {
                ZStack {
                    Circle()
                        .fill(isComplete ? PB.Tracker.green : PB.Tracker.electricBlue)
                    Image(systemName: isComplete ? "checkmark" : "clock.fill")
                        .font(.system(size: 21, weight: .heavy))
                        .foregroundColor(.white)
                }
                .frame(width: 52, height: 52)
                .shadow(color: (isComplete ? PB.Tracker.green : PB.Tracker.electricBlue).opacity(0.35), radius: 16, y: 8)

                VStack(alignment: .leading, spacing: 7) {
                    Text(isComplete ? "You're all caught up." : next.map { "Next up: \($0.itemName)" } ?? "Create a plan to start.")
                        .font(PBType.sans(15, weight: .heavy, relativeTo: .headline))
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.74)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(next.map { "\($0.doseSummary.isEmpty ? "Scheduled dose" : $0.doseSummary) · \($0.scheduledAt.formatted(.dateTime.hour().minute()))" } ?? "Plans automatically fill your diary.")
                        .font(PBType.sans(11.5, relativeTo: .footnote))
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    ProgressView(value: Double(progress))
                        .tint(isComplete ? PB.Tracker.green : PB.Tracker.electricBlue)
                        .background(PB.Surface.bg5)
                        .clipShape(Capsule())
                    Text(total > 0 ? "\(completed) / \(total) completed" : "No scheduled doses today")
                        .font(PBType.mono(10, weight: .heavy))
                        .foregroundColor(PB.Text.tertiary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
            }
        }
        .padding(13)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.modal)
                .fill(
                    LinearGradient(
                        colors: [PB.Tracker.cardBlue.opacity(0.95), PB.Tracker.cardBlue2.opacity(0.96)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.modal).stroke(Color.white.opacity(0.08), lineWidth: 1))
                .shadow(color: PB.Tracker.electricBlue.opacity(0.12), radius: 18, y: 10)
        )
    }

    @ViewBuilder
    private func doseStatusControl(_ entry: ScheduledDoseEntry) -> some View {
        switch entry.status {
        case .completed:
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22, weight: .heavy))
                .foregroundColor(PB.Tracker.green)
        case .skipped:
            Text("Skipped")
                .font(PBType.mono(10, weight: .heavy))
                .foregroundColor(PB.Semantic.warn)
                .padding(.horizontal, 8)
                .frame(height: 24)
                .background(Capsule().fill(PB.Semantic.warnBg))
        case .missed:
            Text("Missed")
                .font(PBType.mono(10, weight: .heavy))
                .foregroundColor(PB.Semantic.err)
                .padding(.horizontal, 8)
                .frame(height: 24)
                .background(Capsule().fill(PB.Semantic.errBg))
        case .planned:
            if isPlanPaused(for: entry) {
                HStack(spacing: 6) {
                    Text("Paused")
                        .font(PBType.mono(10, weight: .heavy))
                        .foregroundColor(PB.Text.tertiary)
                        .padding(.horizontal, 8)
                        .frame(height: 24)
                        .background(Capsule().fill(PB.Surface.bg4))

                    Menu {
                        Button("Open plan") {
                            openPlan(for: entry)
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundColor(PB.Text.tertiary)
                            .frame(width: PB.Space.s6 + 2, height: PB.Space.s6 + 2)
                            .background(Circle().fill(PB.Surface.bg5))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Open paused plan actions for \(entry.itemName)")
                }
            } else if !canActOnScheduledEntry(entry) {
                HStack(spacing: 6) {
                    Text(inactiveDoseActionLabel(for: entry))
                        .font(PBType.mono(10, weight: .heavy))
                        .foregroundColor(PB.Text.tertiary)
                        .padding(.horizontal, 8)
                        .frame(height: 24)
                        .background(Capsule().fill(PB.Surface.bg4))

                    Menu {
                        Button("Add note") { noteEntry = entry }
                        Button("Open plan") {
                            openPlan(for: entry)
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundColor(PB.Text.tertiary)
                            .frame(width: PB.Space.s6 + 2, height: PB.Space.s6 + 2)
                            .background(Circle().fill(PB.Surface.bg5))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Scheduled dose actions for \(entry.itemName)")
                }
            } else {
                HStack(spacing: 6) {
                    Button {
                        JourneyStore.completeScheduledEntry(entry, modelContext: modelContext)
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .heavy))
                            .foregroundColor(.white)
                            .frame(width: PB.Space.s6 + 2, height: PB.Space.s6 + 2)
                            .background(Circle().fill(PB.Tracker.green))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Mark \(entry.itemName) taken")

                    Menu {
                        Button("Add note") { noteEntry = entry }
                        Button("Skip dose") { JourneyStore.skipScheduledEntry(entry, modelContext: modelContext) }
                        Button("Open plan") {
                            openPlan(for: entry)
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundColor(PB.Text.tertiary)
                            .frame(width: PB.Space.s6 + 2, height: PB.Space.s6 + 2)
                            .background(Circle().fill(PB.Surface.bg5))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Scheduled dose actions for \(entry.itemName)")
                }
            }
        }
    }

    private func entryIcon(for entry: ScheduledDoseEntry) -> String {
        if let plan = dosePlans.first(where: { $0.planID == entry.planID }) {
            return plan.itemType.icon
        }
        return "pills.fill"
    }

    private var dateNavigator: some View {
        HStack(spacing: 8) {
            Button {
                vm.moveDay(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 13, weight: .heavy))
                    .frame(width: 34, height: 34)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundColor(PB.Text.primary)
            .background(Circle().fill(PB.Surface.bg3))
            .accessibilityLabel("Previous day")

            DatePicker(
                "Log date",
                selection: $vm.selectedDate,
                in: ...Date.now,
                displayedComponents: .date
            )
            .labelsHidden()
            .tint(PB.Accent.a300)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.md)
                    .fill(PB.Surface.bg3)
                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
            )
            .accessibilityLabel("Choose log date")

            Button {
                vm.selectedDate = .now
            } label: {
                Text("Today")
                    .font(PBType.sans(12, weight: .heavy))
                    .frame(height: 34)
                    .padding(.horizontal, 12)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .foregroundColor(PB.Surface.bg0)
            .background(Capsule().fill(PB.Accent.a500))

            Button {
                vm.moveDay(by: 1)
                if vm.selectedDate > .now {
                    vm.selectedDate = .now
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .heavy))
                    .frame(width: 34, height: 34)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundColor(PB.Text.primary)
            .background(Circle().fill(PB.Surface.bg3))
            .opacity(Calendar.current.isDateInToday(vm.selectedDate) ? 0.35 : 1)
            .accessibilityLabel("Next day")
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 8)
        .accessibilityElement(children: .contain)
    }

    private var activePlansSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Plans")
                    .font(PBType.sans(17, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                Spacer()
                Button("Add plan") {
                    showPlanWizard = true
                }
                .font(PBType.sans(12, weight: .heavy))
                .foregroundColor(PB.Tracker.electricBlue)
                .buttonStyle(.plain)
            }
            .padding(.horizontal, PB.Space.s4)

            VStack(spacing: 8) {
                ForEach(activeDosePlans.prefix(4)) { plan in
                    planCard(plan)
                }
            }
            .padding(.horizontal, PB.Space.s4)
        }
        .padding(.top, 14)
    }

    private func planCard(_ plan: DosePlan) -> some View {
        let generatedCount = SupplementScheduleGenerator.entries(for: plan).count
        let next = scheduledEntries.first { $0.planID == plan.planID && $0.scheduledAt >= Date.now && $0.status == .planned }
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: plan.itemType.icon)
                .font(.system(size: 16, weight: .heavy))
                .foregroundColor(plan.status == .paused ? PB.Semantic.warn : PB.Tracker.electricBlue)
                .frame(width: 38, height: 38)
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.compact)
                        .fill((plan.status == .paused ? PB.Semantic.warn : PB.Tracker.electricBlue).opacity(0.14))
                )

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(plan.itemName)
                        .font(PBType.sans(15, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text(plan.status == .paused ? "Paused" : "Active")
                        .font(PBType.mono(9, weight: .heavy))
                        .foregroundColor(plan.status == .paused ? PB.Semantic.warn : PB.Tracker.green)
                        .padding(.horizontal, 7)
                        .frame(height: 20)
                        .background(Capsule().fill((plan.status == .paused ? PB.Semantic.warn : PB.Tracker.green).opacity(0.14)))
                }
                Text([plan.doseAmount.isEmpty ? nil : "\(plan.doseAmount) \(plan.doseUnit)", plan.route, plan.injectionSite, plan.frequencySummary()].compactMap { $0 }.joined(separator: " · "))
                    .font(PBType.sans(11.5, relativeTo: .footnote))
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(2)
                    .minimumScaleFactor(0.84)
                    .fixedSize(horizontal: false, vertical: true)
                Text(next.map { "Next: \($0.scheduledAt.formatted(.dateTime.month(.abbreviated).day().hour().minute()))" } ?? "\(generatedCount) planned diary entries")
                    .font(PBType.mono(10, weight: .semibold))
                    .foregroundColor(PB.Tracker.electricBlue)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
            Spacer(minLength: 8)

            Menu {
                Button("Edit plan") {
                    editingPlan = plan
                }
                Button(plan.status == .paused ? "Resume plan" : "Pause plan") {
                    if plan.status == .paused {
                        JourneyStore.resumePlan(plan, modelContext: modelContext)
                    } else {
                        JourneyStore.pausePlan(plan, modelContext: modelContext)
                    }
                }
                Button("Delete plan", role: .destructive) {
                    JourneyStore.deletePlan(plan, modelContext: modelContext)
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundColor(PB.Text.tertiary)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(PB.Surface.bg5))
            }
            .accessibilityLabel("Plan actions for \(plan.itemName)")
        }
        .padding(11)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.lg)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.strong, lineWidth: 1))
        )
    }

    private var calendarDiarySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Calendar")
                    .font(PBType.sans(14.5, weight: .heavy, relativeTo: .subheadline))
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)
                Spacer()
                Button("View calendar") {
                    selectedTool = .diary
                }
                .font(PBType.sans(11.5, weight: .heavy, relativeTo: .caption))
                .foregroundColor(PB.Accent.a300)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .buttonStyle(.plain)
            }
                .padding(.horizontal, PB.Space.s4)
            weekStrip
                .padding(.top, -2)
            Text("Dots mark planned doses. Select a date to see scheduled doses, completed logs, and notes together.")
                .font(PBType.sans(10.5, relativeTo: .caption2))
                .foregroundColor(PB.Text.tertiary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, PB.Space.s4)
            dosesSection
            if homePresentation.showsRecentNotes {
                recentNotesPreviewSection
            }
        }
        .padding(.top, 14)
    }

    // MARK: - 7-day strip

    private var weekStrip: some View {
        let days = weekDates()
        return VStack(alignment: .leading, spacing: 6) {
            Text(weekRangeLabel(days)).pbMicro()
            HStack(spacing: 4) {
                ForEach(Array(days.enumerated()), id: \.offset) { idx, date in
                    dayCell(date: date, index: idx)
                }
            }
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.top, 12)
    }

    private func weekDates() -> [Date] {
        let cal = Calendar.current
        let startOfWeek = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: vm.selectedDate)) ?? vm.selectedDate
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
        let entriesForDay = scheduledEntries.filter { cal.isDate($0.scheduledAt, inSameDayAs: date) }
        let hasCompletedPlan = entriesForDay.contains { $0.status == .completed }
        let hasPlannedDose = entriesForDay.contains { $0.status == .planned }
        let state: DayState
        if hasDose || hasCompletedPlan {
            state = .done
        } else if isPast && hasPlannedDose {
            state = .missed
        } else if hasPlannedDose {
            state = .planned
        } else if isToday {
            state = .today
        } else {
            state = .empty
        }
        let labels = ["M", "T", "W", "T", "F", "S", "S"]
        return Button {
            vm.selectedDate = date
        } label: {
            VStack(spacing: 1) {
                Text(labels[index])
                    .font(PBType.mono(9))
                    .tracking(0.8)
                    .foregroundColor(PB.Text.quaternary)
                Text("\(cal.component(.day, from: date))")
                    .font(PBType.mono(13, weight: .semibold))
                    .foregroundColor(state == .empty ? PB.Text.tertiary : PB.Text.primary)
                switch state {
                case .done:
                    Image(systemName: "checkmark")
                        .font(.system(size: 8, weight: .heavy))
                        .foregroundColor(PB.Semantic.ok)
                case .today:
                    Circle().fill(PB.Accent.a300).frame(width: 3, height: 3)
                case .planned:
                    Circle().fill(PB.Accent.a300.opacity(0.75)).frame(width: 4, height: 4)
                case .missed:
                    Circle().fill(PB.Semantic.warn).frame(width: 4, height: 4)
                case .empty:
                    Color.clear.frame(height: 8)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 45)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: PB.Radius.xs)
                    .fill(state.bg)
                    .overlay(
                        RoundedRectangle(cornerRadius: PB.Radius.xs)
                            .stroke(cal.isDate(date, inSameDayAs: vm.selectedDate) ? PB.Accent.a500 : PB.Hairline.regular, lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    enum DayState {
        case done, today, missed, planned, empty

        var bg: Color {
            switch self {
            case .done:    PB.Semantic.okBg
            case .today:   PB.Accent.bg
            case .missed:  PB.Surface.bg3
            case .planned: PB.Surface.bg3
            case .empty:   PB.Surface.bg2
            }
        }
    }

    // MARK: - Today's log entries

    private var dosesSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(todaySectionTitle)
                .font(PBType.sans(15, weight: .heavy))
                .foregroundColor(PB.Text.primary)
            .padding(.horizontal, PB.Space.s4)

            if selectedScheduledEntries.isEmpty && selectedTodaysDoses.isEmpty {
                emptyDosesCard
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(selectedScheduledEntries.enumerated()), id: \.element.persistentModelID) { idx, entry in
                        scheduledDoseRow(entry: entry, isLast: selectedTodaysDoses.isEmpty && idx == selectedScheduledEntries.count - 1)
                    }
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

    private var todaySectionTitle: String {
        if Calendar.current.isDateInToday(vm.selectedDate) {
            return "Due today"
        }
        return vm.selectedDate.formatted(.dateTime.month(.abbreviated).day())
    }

    private var emptyDosesCard: some View {
        emptyDosesCardContent
    }

    private var emptyDosesCardContent: some View {
        let next = upcomingScheduledEntries.first
        return HStack(spacing: 12) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(PB.Accent.a300)
                .frame(width: 34, height: 34)
                .background(Circle().fill(PB.Accent.bg))
            VStack(alignment: .leading, spacing: 2) {
                Text("No doses due today")
                    .font(PBType.sans(14, weight: .semibold))
                    .foregroundColor(PB.Text.primary)
                Text(next.map { "Next dose: \($0.itemName), \($0.scheduledAt.formatted(.dateTime.month(.abbreviated).day().hour().minute()))" } ?? "Use Add plan if you want to schedule something.")
                    .font(PBType.sans(12))
                    .foregroundColor(PB.Text.tertiary)
                    .lineLimit(2)
            }
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
        .padding(.horizontal, PB.Space.s4)
    }

    // MARK: - Diary notes

    private var recentNotesPreviewSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Recent notes")
                    .font(PBType.sans(13, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                Spacer()
                Button {
                    showDiaryNote = true
                } label: {
                    Label("Add note", systemImage: "plus.circle")
                        .font(PBType.sans(11, weight: .heavy))
                        .foregroundColor(PB.Accent.a300)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, PB.Space.s4)

            VStack(spacing: 0) {
                ForEach(Array(diaryNotes.prefix(2).enumerated()), id: \.element.persistentModelID) { idx, note in
                    diaryRow(note: note, isLast: idx == min(1, diaryNotes.count - 1))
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

    private var diarySection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("— DIARY NOTES").pbMicro()
                Spacer()
                Button {
                    showDiaryNote = true
                } label: {
                    Label("Add note", systemImage: "square.and.pencil")
                        .font(PBType.label)
                        .foregroundColor(PB.Accent.a300)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, PB.Space.s4)

            VStack(spacing: 0) {
                if selectedDiaryNotes.isEmpty {
                    HStack(spacing: 10) {
                        Image(systemName: "note.text")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(PB.Text.tertiary)
                        Text("No notes yet. Track weight, side effects, appetite, goals, mood, sleep, training, or anything that explains how today felt.")
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                } else {
                    ForEach(Array(selectedDiaryNotes.enumerated()), id: \.element.persistentModelID) { idx, note in
                        diaryRow(note: note, isLast: idx == selectedDiaryNotes.count - 1)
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

    private func diaryRow(note: DiaryNote, isLast: Bool) -> some View {
        let dateLabel = diaryDateLabel(note.timestamp)
        let timeLabel = note.timestamp.formatted(.dateTime.hour().minute())
        let relatedContext = relatedIntakeContext(for: note)
        let metrics = [
            note.formattedWeight,
            note.mood.map { "Mood \($0)/5" },
            note.energy.map { "Energy \($0)/5" },
            note.sleepQuality.map { "Sleep \($0)/5" },
            note.appetite.flatMap { $0.isEmpty ? nil : "Appetite \($0)" }
        ].compactMap { $0 }

        return VStack(alignment: .leading, spacing: 5) {
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(dateLabel)
                        .font(PBType.mono(10, weight: .heavy))
                        .foregroundColor(PB.Accent.a300)
                    Text(timeLabel)
                        .font(PBType.mono(9, weight: .semibold))
                        .foregroundColor(PB.Text.tertiary)
                }
                Spacer()
                Menu {
                    Button {
                        editingDiaryNote = note
                    } label: {
                        Label("Edit Note", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        deletingDiaryNote = note
                    } label: {
                        Label("Delete Note", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(PB.Text.tertiary)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(PB.Surface.bg2))
                }
                .buttonStyle(.plain)
            }
            if let relatedContext {
                Text("Related intake: \(relatedContext)")
                    .font(PBType.mono(10, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !note.note.isEmpty {
                Text("Note: \(note.note)")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !metrics.isEmpty {
                Text(metrics.joined(separator: " · "))
                    .font(PBType.mono(10, weight: .semibold))
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            optionalDiaryLine("Side effects", note.sideEffects)
            optionalDiaryLine("Workout", note.workout)
            optionalDiaryLine("Goal", note.goalProgress)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    private func diaryDateLabel(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today · \(date.formatted(.dateTime.month(.abbreviated).day().year()))"
        }
        if calendar.isDateInYesterday(date) {
            return "Yesterday · \(date.formatted(.dateTime.month(.abbreviated).day().year()))"
        }
        return date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day().year())
    }

    private func relatedIntakeContext(for note: DiaryNote) -> String? {
        let calendar = Calendar.current
        let logMatches = recentLogs
            .filter { calendar.isDate($0.timestamp, inSameDayAs: note.timestamp) }
            .map { log in
                (
                    date: log.timestamp,
                    label: "\(log.peptideName.isEmpty ? "Dose log" : log.peptideName), \(amountDisplay(for: log).formatted)"
                )
            }
        let scheduledMatches = scheduledEntries
            .filter { calendar.isDate($0.scheduledAt, inSameDayAs: note.timestamp) }
            .map { entry in
                (
                    date: entry.scheduledAt,
                    label: [entry.itemName, entry.doseSummary]
                        .filter { !$0.isEmpty }
                        .joined(separator: ", ")
                )
            }
        return (logMatches + scheduledMatches)
            .min { lhs, rhs in
                abs(lhs.date.timeIntervalSince(note.timestamp)) < abs(rhs.date.timeIntervalSince(note.timestamp))
            }?
            .label
    }

    @ViewBuilder
    private func optionalDiaryLine(_ title: String, _ value: String?) -> some View {
        if let value, !value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Text("\(title): \(value)")
                .font(PBType.bodySmall)
                .foregroundColor(PB.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func doseRow(dose: DoseLog, isLast: Bool) -> some View {
        let cal = Calendar.current
        let isDone = dose.wasTaken
        let dayLabel = dose.timestamp.formatted(.dateTime.weekday(.abbreviated))
        let timeLabel = String(format: "%02d:%02d", cal.component(.hour, from: dose.timestamp), cal.component(.minute, from: dose.timestamp))
        let amount = amountDisplay(for: dose)
        return HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 1) {
                Text(dayLabel).font(PBType.mono(11, weight: .semibold)).foregroundColor(PB.Text.primary)
                Text(timeLabel).font(PBType.mono(9)).foregroundColor(PB.Text.quaternary)
            }
            .frame(width: 38, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(dose.peptideName.isEmpty ? "Manual log" : dose.peptideName)
                    .font(PBType.sans(13, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                Text("\(amount.formatted) · \(dose.injectionSite ?? RouteDisplayName.make(dose.route))")
                    .font(PBType.sans(11.5))
                    .foregroundColor(PB.Text.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
            }
                .frame(maxWidth: .infinity, alignment: .leading)
            if isDone {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .heavy)).foregroundColor(PB.Semantic.ok)
                Button {
                    beginEditing(dose)
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundColor(PB.Accent.a300)
                        .frame(width: PB.Space.s6 + 2, height: PB.Space.s6 + 2)
                        .background(Circle().fill(PB.Accent.bg))
                }
                .buttonStyle(.plain)
            } else if cal.isDateInToday(dose.timestamp) {
                Button("Record") { vm.markTaken(dose, modelContext: modelContext) }
                    .font(PBType.mono(10, weight: .semibold))
                    .tracking(1.0)
                    .textCase(.uppercase)
                    .foregroundColor(PB.Surface.bg0)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(Capsule().fill(PB.Accent.a500))
                    .buttonStyle(.plain)
            } else {
                Text("Planned")
                    .font(PBType.mono(9, weight: .heavy))
                    .foregroundColor(PB.Text.tertiary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
        .padding(.horizontal, 10).padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            if isDone { beginEditing(dose) }
        }
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    private func scheduledDoseRow(entry: ScheduledDoseEntry, isLast: Bool) -> some View {
        let timeLabel = entry.scheduledAt.formatted(.dateTime.hour().minute())
        let isPaused = isPlanPaused(for: entry)
        let canAct = canActOnScheduledEntry(entry)
        let displayStatus = isPaused && entry.status == .planned ? "PAUSED" : entry.status.rawValue.uppercased()
        let statusColor: Color = {
            if isPaused && entry.status == .planned {
                return PB.Text.tertiary
            }
            switch entry.status {
            case .planned: return PB.Accent.a300
            case .completed: return PB.Semantic.ok
            case .skipped: return PB.Semantic.warn
            case .missed: return PB.Semantic.err
            }
        }()
        return VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(timeLabel)
                        .font(PBType.mono(11, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
                    Text(displayStatus)
                        .font(PBType.mono(8, weight: .heavy))
                        .foregroundColor(statusColor)
                }
                .frame(width: 58, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.itemName)
                        .font(PBType.sans(13, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                    Text([entry.doseSummary, entry.route, entry.injectionSite].compactMap { value in
                        guard let value, !value.isEmpty else { return nil }
                        return value
                    }.joined(separator: " · "))
                        .font(PBType.sans(11.5))
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                if entry.status == .planned {
                    if isPaused {
                        Text("Paused")
                            .font(PBType.mono(9, weight: .heavy))
                            .foregroundColor(PB.Text.tertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .padding(.horizontal, 8)
                            .frame(height: 26)
                            .background(Capsule().fill(PB.Surface.bg4))
                    } else if !canAct {
                        Text(inactiveDoseActionLabel(for: entry))
                            .font(PBType.mono(9, weight: .heavy))
                            .foregroundColor(PB.Text.tertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                            .padding(.horizontal, 8)
                            .frame(height: 26)
                            .background(Capsule().fill(PB.Surface.bg4))
                    } else {
                        Button {
                            JourneyStore.completeScheduledEntry(entry, modelContext: modelContext)
                        } label: {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundColor(PB.Semantic.ok)
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(PB.Semantic.okBg))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Complete dose")

                        Button {
                            JourneyStore.skipScheduledEntry(entry, modelContext: modelContext)
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundColor(PB.Semantic.warn)
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(PB.Surface.bg4))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Skip dose")
                    }
                }
                Menu {
                    if !isPaused {
                        Button("Add note") {
                            noteEntry = entry
                        }
                    }
                    Button("Open plan") {
                        openPlan(for: entry)
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(PB.Text.secondary)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(PB.Surface.bg4))
                }
                .buttonStyle(.plain)
            }
            if let note = entry.userNote, !note.isEmpty {
                Text(note)
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 9)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    private func openPlan(for entry: ScheduledDoseEntry) {
        if let plan = dosePlans.first(where: { $0.planID == entry.planID }) {
            editingPlan = plan
            return
        }
        missingPlanMessage = "No saved plan is connected to \(entry.itemName). You can create a recurring plan from here."
    }

    // MARK: - Recent logs (compact mono list)

    private var recentLogsSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Recent activity")
                    .font(PBType.sans(15, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                Spacer()
                Button("See all") { selectedTool = .diary }
                    .font(PBType.sans(12, weight: .heavy))
                    .foregroundColor(PB.Tracker.electricBlue)
                    .buttonStyle(.plain)
            }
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
        let amount = amountDisplay(for: log)
        return Button {
            beginEditing(log)
        } label: {
            HStack(spacing: 8) {
                Text(weekDayLabel(log.timestamp))
                    .font(PBType.mono(10))
                    .foregroundColor(PB.Text.tertiary)
                    .frame(width: 54, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(log.peptideName.isEmpty ? "Entry" : log.peptideName)
                        .font(PBType.sans(13, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                        .lineLimit(1)
                    Text("\(amount.formatted) · \(RouteDisplayName.make(log.route))\(log.injectionSite.map { " · \($0)" } ?? "")")
                        .font(PBType.sans(11.5, weight: .semibold))
                        .foregroundColor(PB.Text.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.78)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text(log.wasTaken ? "Taken" : "Logged")
                    .font(PBType.mono(10, weight: .heavy))
                    .foregroundColor(PB.Tracker.green)
                    .padding(.horizontal, 8)
                    .frame(height: 24)
                    .background(Capsule().fill(PB.Tracker.green.opacity(0.14)))
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 10).padding(.vertical, 7)
        .overlay(alignment: .bottom) {
            if !isLast { Rectangle().fill(PB.Hairline.regular).frame(height: 1) }
        }
    }

    private func beginEditing(_ log: DoseLog) {
        editingLog = log
    }

    private func weekDayLabel(_ date: Date) -> String {
        let week = (Calendar.current.dateComponents([.weekOfYear], from: selectedActivePeptide?.startDate ?? date, to: date).weekOfYear ?? 0) + 1
        return "W\(max(1, week)) · \(date.formatted(.dateTime.weekday(.abbreviated)))"
    }

    private func amountDisplay(for log: DoseLog) -> JourneyAmountDisplay {
        JourneyAmountDisplay.make(
            amount: log.doseAmount,
            fallbackUnit: selectedActivePeptide.map(fallbackUnit(for:)) ?? RouteDisplayName.defaultUnit(for: log.route)
        )
    }

    private func fallbackUnit(for active: ActivePeptide) -> String {
        if let supplyUnit = active.supplyUnit, !supplyUnit.isEmpty {
            return supplyUnit
        }
        let unitFromSavedAmount = JourneyAmountDisplay
            .make(amount: active.dosage, fallbackUnit: RouteDisplayName.defaultUnit(for: active.route))
            .unit
        if !unitFromSavedAmount.isEmpty && unitFromSavedAmount != "unit" {
            return unitFromSavedAmount
        }
        if let sourceDose = sourcePeptide(for: active)?.dosage?.typicalDose {
            return StackEntryCatalog.doseUnitKey(for: sourceDose)
        }
        return RouteDisplayName.defaultUnit(for: active.route)
    }

    private func sourcePeptide(for active: ActivePeptide) -> Peptide? {
        PeptideCatalog.build().first { peptide in
            peptide.id.uuidString == active.peptideID || peptide.slug == active.peptideID
        }
    }

    private var emptyRecentLogRow: some View {
        HStack(spacing: 8) {
            Image(systemName: "tray")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(PB.Text.tertiary)
            Text(selectedActivePeptide == nil ? "No log entries yet" : "No logs for \(activePeptideName) yet")
                .font(PBType.sans(12))
                .foregroundColor(PB.Text.secondary)
                .lineLimit(1)
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
    }

}

private struct TrackerAddActionSheet: View {
    let onSelect: (TrackerAddAction) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Capsule()
                .fill(PB.Hairline.regular)
                .frame(width: 42, height: 4)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

            Text("What do you want to add?")
                .font(PBType.sans(22, weight: .heavy))
                .foregroundColor(PB.Text.primary)

            VStack(spacing: 8) {
                ForEach(TrackerAddAction.allCases) { action in
                    Button {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                            onSelect(action)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: action.icon)
                                .font(.system(size: 15, weight: .heavy))
                                .foregroundColor(PB.Accent.a300)
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(PB.Accent.bg))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(action.title)
                                    .font(PBType.sans(15, weight: .heavy))
                                    .foregroundColor(PB.Text.primary)
                                Text(action.detail)
                                    .font(PBType.sans(12))
                                    .foregroundColor(PB.Text.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundColor(PB.Text.tertiary)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.md)
                                .fill(PB.Surface.bg3)
                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("Reminder logs only. Follow clinician guidance where applicable.")
                .font(PBType.sans(11))
                .foregroundColor(PB.Text.tertiary)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(PB.Space.s4)
        .background(PB.Surface.bg1.ignoresSafeArea())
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

enum SupplementPlanPickerOptions {
    static func dexPeptides(from peptides: [Peptide]) -> [Peptide] {
        peptides
            .filter(\.isTrackableInPersonalLog)
            .sorted { lhs, rhs in
                lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
            }
    }
}

private struct QuickLogSheet: View {
    let activePeptides: [ActivePeptide]
    let initialSelection: PersistentIdentifier?
    let initialDate: Date
    let onSave: (String, String, String, String, Date, String?, String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var itemType: TrackableItemType = .medication
    @State private var itemName = ""
    @State private var selectedID: PersistentIdentifier?
    @State private var logDate: Date
    @State private var amount = ""
    @State private var unit = "mg"
    @State private var route = "Oral"
    @State private var selectedContext = "Not specified"
    @State private var customContext = ""
    @State private var notes = ""

    init(
        activePeptides: [ActivePeptide],
        initialSelection: PersistentIdentifier?,
        initialDate: Date,
        onSave: @escaping (String, String, String, String, Date, String?, String?) -> Void
    ) {
        self.activePeptides = activePeptides
        self.initialSelection = initialSelection
        self.initialDate = initialDate
        self.onSave = onSave
        _logDate = State(initialValue: initialDate)
    }

    private var selectedPeptide: ActivePeptide? {
        guard let selectedID else { return nil }
        return sortedActivePeptides.first(where: { $0.persistentModelID == selectedID })
    }

    private var resolvedItemName: String {
        itemName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var resolvedItemID: String {
        "one-off-\(resolvedItemName.lowercased().replacingOccurrences(of: " ", with: "-"))"
    }

    private var routeOptions: [String] {
        var options: [String] = []
        for candidate in sortedActivePeptides.map({ RouteDisplayName.make($0.route) }) + [route, "Oral", "SC injection", "IM injection", "Topical", "Nasal", "Other"] {
            let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, !options.contains(trimmed) else { continue }
            options.append(trimmed)
        }
        return options
    }

    private var sortedActivePeptides: [ActivePeptide] {
        activePeptides.sorted { lhs, rhs in
            lhs.peptideName.localizedStandardCompare(rhs.peptideName) == .orderedAscending
        }
    }

    private var doseInput: StackDoseInput {
        StackDoseInput(amount: amount, unit: unit)
    }

    private var canSave: Bool {
        !resolvedItemName.isEmpty && doseInput.isReadyToSave
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text("Log one-off dose")
                        .font(PBType.sans(26, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
                    Text("Record something you already took once. This does not create a recurring plan.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)

                    DatePicker("Log date", selection: $logDate, in: ...Date.now, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                        .tint(PB.Accent.a300)

                    Picker("Type", selection: $itemType) {
                        ForEach(TrackableItemType.allCases) { type in
                            Label(type.label, systemImage: type.icon).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(PB.Accent.a300)

                    TextField("Ibuprofen, Vitamin D, BPC-157, custom item...", text: $itemName)
                        .textFieldStyle(.roundedBorder)

                    if !activePeptides.isEmpty {
                        Picker("Use saved peptide", selection: selectedBinding) {
                            Text("Custom one-off item").tag(Optional<PersistentIdentifier>.none)
                            ForEach(sortedActivePeptides) { peptide in
                                Text(peptide.peptideName).tag(Optional(peptide.persistentModelID))
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(PB.Accent.a300)
                    }

                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Amount")
                                .font(PBType.mono(10, weight: .heavy))
                                .tracking(0.9)
                                .foregroundColor(PB.Text.secondary)
                            TextField("Amount", text: $amount)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Unit")
                                .font(PBType.mono(10, weight: .heavy))
                                .tracking(0.9)
                                .foregroundColor(PB.Text.secondary)
                            Picker("Unit", selection: $unit) {
                                ForEach(Self.doseUnitOptions, id: \.self) { unit in
                                    Text(unit).tag(unit)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(PB.Accent.a300)
                        }
                    }

                    if let validationError = doseInput.validationError {
                        Text(validationError)
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Semantic.warn)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Administration route")
                            .font(PBType.mono(10, weight: .heavy))
                            .tracking(0.9)
                            .foregroundColor(PB.Text.secondary)
                        Picker("Administration route", selection: $route) {
                            ForEach(routeOptions, id: \.self) { option in
                                Text(option).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(PB.Accent.a300)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(siteFieldTitle)
                            .font(PBType.mono(10, weight: .semibold))
                            .tracking(0.7)
                            .foregroundColor(PB.Text.secondary)
                        Picker(siteFieldTitle, selection: $selectedContext) {
                            ForEach(contextOptions, id: \.self) { option in
                                Text(option).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(PB.Accent.a300)
                        Text(siteFieldHelp)
                            .font(PBType.sans(11))
                            .foregroundColor(PB.Text.tertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if selectedContext == "Other" {
                        TextField("Custom context", text: $customContext)
                            .textFieldStyle(.roundedBorder)
                    }

                    TextField("Note (optional)", text: $notes)
                        .textFieldStyle(.roundedBorder)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(PB.Space.s4)
                .padding(.bottom, 88)
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                Button {
                    onSave(
                        resolvedItemID,
                        resolvedItemName,
                        doseInput.formattedDose,
                        route,
                        logDate,
                        selectedContextValue,
                        notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes
                    )
                } label: {
                    Text("Save log")
                }
                .buttonStyle(PBSolidButtonStyle(tone: .accent))
                .disabled(!canSave)
                .padding(.horizontal, PB.Space.s4)
                .padding(.top, PB.Space.s3)
                .padding(.bottom, PB.SafeArea.ctaBottomInset)
                .background(PB.Surface.bg1)
            }
            .onAppear {
                selectedID = initialSelection
                resetDefaultsForSelectedPeptide()
            }
            .onChange(of: selectedID) {
                resetDefaultsForSelectedPeptide()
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
            get: { selectedID },
            set: {
                selectedID = $0
                resetDefaultsForSelectedPeptide()
            }
        )
    }

    private var contextOptions: [String] {
        LogEntrySiteOptions.options(for: route)
    }

    private var usesInjectionRoute: Bool {
        let normalized = route.lowercased()
        return normalized.contains("injection") ||
        normalized.contains("subq") ||
        normalized.contains("subcutaneous") ||
        normalized.contains("intramuscular") ||
        normalized == "sc" ||
        normalized == "im"
    }

    private var siteFieldTitle: String {
        usesInjectionRoute ? "Injection site" : "Site / context optional"
    }

    private var siteFieldHelp: String {
        usesInjectionRoute
            ? "Saved with this log and reflected in Injection Sites."
            : "Optional context for non-injection entries."
    }

    private var selectedContextValue: String? {
        if selectedContext == "Not specified" { return nil }
        if selectedContext == "Other" {
            let trimmed = customContext.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        return selectedContext
    }

    private func resetDefaultsForSelectedPeptide() {
        guard let selectedPeptide else {
            selectedContext = "Not specified"
            customContext = ""
            return
        }
        itemType = .peptide
        itemName = selectedPeptide.peptideName
        let display = JourneyAmountDisplay.make(
            amount: selectedPeptide.dosage,
            fallbackUnit: Self.fallbackUnit(for: selectedPeptide) ?? RouteDisplayName.defaultUnit(for: selectedPeptide.route)
        )
        amount = display.amount == "—" ? "" : display.amount
        if !display.unit.isEmpty {
            unit = display.unit
        }
        route = RouteDisplayName.make(selectedPeptide.route)
        selectedContext = "Not specified"
        customContext = ""
    }

    private static let doseUnitOptions = ["mg", "mcg", "g", "IU", "ml", "tablet", "tablets", "capsule", "capsules", "drops", "scoops"]

    private static func fallbackUnit(for active: ActivePeptide) -> String? {
        if let supplyUnit = active.supplyUnit, !supplyUnit.isEmpty {
            return supplyUnit
        }
        let display = JourneyAmountDisplay.make(
            amount: active.dosage,
            fallbackUnit: RouteDisplayName.defaultUnit(for: active.route)
        )
        return display.unit.isEmpty ? nil : display.unit
    }
}

private struct DiaryNoteSheet: View {
    let initialDate: Date
    let noteToEdit: DiaryNote?
    let onSave: (Date, String, Double?, String?, Int?, Int?, Int?, String?, String?, String?, String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var noteDate: Date
    @State private var note = ""
    @State private var weight = ""
    @State private var weightUnit = DiaryWeightUnit.kg.rawValue
    @State private var mood = 0
    @State private var energy = 0
    @State private var sleep = 0
    @State private var sideEffects = ""
    @State private var workout = ""
    @State private var goalProgress = ""
    @State private var appetite = ""

    init(
        initialDate: Date,
        noteToEdit: DiaryNote? = nil,
        onSave: @escaping (Date, String, Double?, String?, Int?, Int?, Int?, String?, String?, String?, String?) -> Void
    ) {
        self.initialDate = initialDate
        self.noteToEdit = noteToEdit
        self.onSave = onSave
        _noteDate = State(initialValue: noteToEdit?.timestamp ?? initialDate)
        _note = State(initialValue: noteToEdit?.note ?? "")
        _weight = State(initialValue: noteToEdit?.weight.map { $0.formatted() } ?? "")
        _weightUnit = State(initialValue: noteToEdit?.weightUnitRaw ?? DiaryWeightUnit.kg.rawValue)
        _mood = State(initialValue: noteToEdit?.mood ?? 0)
        _energy = State(initialValue: noteToEdit?.energy ?? 0)
        _sleep = State(initialValue: noteToEdit?.sleepQuality ?? 0)
        _sideEffects = State(initialValue: noteToEdit?.sideEffects ?? "")
        _workout = State(initialValue: noteToEdit?.workout ?? "")
        _goalProgress = State(initialValue: noteToEdit?.goalProgress ?? "")
        _appetite = State(initialValue: noteToEdit?.appetite ?? "")
    }

    private var hasContent: Bool {
        [note, weight, sideEffects, workout, goalProgress, appetite]
            .contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty } ||
            mood > 0 || energy > 0 || sleep > 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text(noteToEdit == nil ? "Add diary note" : "Edit diary note")
                        .font(PBType.sans(26, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
                    Text("Examples: current weight, appetite, side effects, mood, sleep, workout, goal progress, or anything that explains how today felt.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    DatePicker("Note date", selection: $noteDate, in: ...Date.now, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.compact)
                        .tint(PB.Accent.a300)

                    TextEditor(text: $note)
                        .font(PBType.body)
                        .foregroundColor(PB.Text.primary)
                        .frame(minHeight: 96)
                        .padding(8)
                        .scrollContentBackground(.hidden)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.md)
                                .fill(PB.Surface.bg3)
                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
                        )

                    HStack(alignment: .top, spacing: 10) {
                        weightField
                        labeledTextField("Appetite", text: $appetite, placeholder: "low / normal")
                    }

                    ratingRow("Mood", value: $mood)
                    ratingRow("Energy", value: $energy)
                    ratingRow("Sleep", value: $sleep)

                    labeledTextField("Side effects", text: $sideEffects, placeholder: "nausea, headache, site reaction")
                    labeledTextField("Workout", text: $workout, placeholder: "steps, training, recovery")
                    labeledTextField("Goal progress", text: $goalProgress, placeholder: "weekly win, blocker, next target")
                }
                .padding(PB.Space.s4)
                .padding(.bottom, 88)
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .safeAreaInset(edge: .bottom) {
                Button {
                    onSave(
                        noteDate,
                        note.trimmingCharacters(in: .whitespacesAndNewlines),
                        Double(weight.trimmingCharacters(in: .whitespacesAndNewlines)),
                        resolvedWeightUnit,
                        mood == 0 ? nil : mood,
                        energy == 0 ? nil : energy,
                        sleep == 0 ? nil : sleep,
                        optional(sideEffects),
                        optional(workout),
                        optional(goalProgress),
                        optional(appetite)
                    )
                    dismiss()
                } label: {
                    Text(noteToEdit == nil ? "Save note" : "Update note")
                }
                .buttonStyle(PBSolidButtonStyle(tone: .accent))
                .disabled(!hasContent)
                .padding(.horizontal, PB.Space.s4)
                .padding(.top, PB.Space.s3)
                .padding(.bottom, PB.SafeArea.ctaBottomInset)
                .background(PB.Surface.bg1)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(PB.Text.secondary)
                }
            }
        }
    }

    private var weightField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Weight")
                .font(PBType.mono(10, weight: .heavy))
                .tracking(0.9)
                .foregroundColor(PB.Text.secondary)
            HStack(spacing: 8) {
                TextField("e.g. 91.2", text: $weight)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                Picker("Unit", selection: $weightUnit) {
                    ForEach(DiaryWeightUnit.allCases) { unit in
                        Text(unit.label).tag(unit.rawValue)
                    }
                }
                .pickerStyle(.menu)
                .tint(PB.Accent.a300)
                .frame(width: 78)
            }
        }
    }

    private var resolvedWeightUnit: String? {
        let trimmedWeight = weight.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedWeight.isEmpty else { return nil }
        return weightUnit
    }

    private func labeledTextField(_ title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(PBType.mono(10, weight: .heavy))
                .tracking(0.9)
                .foregroundColor(PB.Text.secondary)
            TextField(placeholder, text: text)
                .textFieldStyle(.roundedBorder)
        }
    }

    private func ratingRow(_ title: String, value: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(title) \(value.wrappedValue == 0 ? "" : "\(value.wrappedValue)/5")")
                .font(PBType.mono(10, weight: .heavy))
                .tracking(0.9)
                .foregroundColor(PB.Text.secondary)
            HStack(spacing: 8) {
                ForEach(1...5, id: \.self) { score in
                    Button {
                        value.wrappedValue = value.wrappedValue == score ? 0 : score
                    } label: {
                        Text("\(score)")
                            .font(PBType.mono(12, weight: .heavy))
                            .foregroundColor(value.wrappedValue == score ? PB.Surface.bg0 : PB.Text.secondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 34)
                            .background(
                                RoundedRectangle(cornerRadius: PB.Radius.xs)
                                    .fill(value.wrappedValue == score ? PB.Accent.a300 : PB.Surface.bg3)
                                    .overlay(RoundedRectangle(cornerRadius: PB.Radius.xs).stroke(value.wrappedValue == score ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func optional(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}

private struct EditLogSheet: View {
    let log: DoseLog
    let activePeptides: [ActivePeptide]
    let onSave: (ActivePeptide, String, String, Date, String?, String?) -> Void
    let onDelete: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedID: PersistentIdentifier?
    @State private var logDate: Date
    @State private var amount: String
    @State private var unit: String
    @State private var route: String
    @State private var selectedContext: String
    @State private var customContext: String
    @State private var notes: String
    @State private var showDeleteConfirmation = false

    init(
        log: DoseLog,
        activePeptides: [ActivePeptide],
        onSave: @escaping (ActivePeptide, String, String, Date, String?, String?) -> Void,
        onDelete: @escaping () -> Void
    ) {
        self.log = log
        self.activePeptides = activePeptides
        self.onSave = onSave
        self.onDelete = onDelete

        let sortedActivePeptides = activePeptides.sorted { lhs, rhs in
            lhs.peptideName.localizedStandardCompare(rhs.peptideName) == .orderedAscending
        }
        let active = sortedActivePeptides.first { $0.peptideID == log.peptideID } ?? sortedActivePeptides.first
        let display = JourneyAmountDisplay.make(
            amount: log.doseAmount,
            fallbackUnit: active.flatMap(Self.fallbackUnit(for:)) ?? RouteDisplayName.defaultUnit(for: log.route)
        )
        let initialRoute = RouteDisplayName.make(log.route)
        let siteState = Self.siteState(for: log.injectionSite, route: initialRoute)

        _selectedID = State(initialValue: active?.persistentModelID)
        _logDate = State(initialValue: log.timestamp)
        _amount = State(initialValue: display.amount == "—" ? "" : display.amount)
        _unit = State(initialValue: display.unit.isEmpty ? StackEntryCatalog.doseUnits[0] : display.unit)
        _route = State(initialValue: initialRoute.isEmpty ? active.map { RouteDisplayName.make($0.route) } ?? "" : initialRoute)
        _selectedContext = State(initialValue: siteState.selected)
        _customContext = State(initialValue: siteState.custom)
        _notes = State(initialValue: log.notes ?? "")
    }

    private var selectedPeptide: ActivePeptide? {
        if let selectedID,
           let match = sortedActivePeptides.first(where: { $0.persistentModelID == selectedID }) {
            return match
        }
        return sortedActivePeptides.first
    }

    private var selectedBinding: Binding<PersistentIdentifier?> {
        Binding(
            get: { selectedID ?? sortedActivePeptides.first?.persistentModelID },
            set: { selectedID = $0 }
        )
    }

    private var routeOptions: [String] {
        var options: [String] = []
        for candidate in sortedActivePeptides.map({ RouteDisplayName.make($0.route) }) + [route, "SC injection", "IM injection", "Oral", "Nasal", "Topical"] {
            let trimmed = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, !options.contains(trimmed) else { continue }
            options.append(trimmed)
        }
        return options
    }

    private var sortedActivePeptides: [ActivePeptide] {
        activePeptides.sorted { lhs, rhs in
            lhs.peptideName.localizedStandardCompare(rhs.peptideName) == .orderedAscending
        }
    }

    private var contextOptions: [String] {
        LogEntrySiteOptions.options(for: route)
    }

    private var usesInjectionRoute: Bool {
        let normalized = route.lowercased()
        return normalized.contains("injection") ||
            normalized.contains("subq") ||
            normalized.contains("subcutaneous") ||
            normalized.contains("intramuscular") ||
            normalized == "sc" ||
            normalized == "im"
    }

    private var siteFieldTitle: String {
        usesInjectionRoute ? "Injection site" : "Site / context"
    }

    private var siteFieldHelp: String {
        usesInjectionRoute
            ? "Saved with this log and reflected in Injection Sites."
            : "Optional context for non-injection entries."
    }

    private var doseInput: StackDoseInput {
        StackDoseInput(amount: amount, unit: unit)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text("Edit log entry")
                        .font(PBType.sans(26, weight: .semibold))
                        .foregroundColor(PB.Text.primary)
                    Text("Fix the date, amount, route, site, or note.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)

                    DatePicker("Log date", selection: $logDate, in: ...Date.now, displayedComponents: .date)
                        .datePickerStyle(.compact)
                        .tint(PB.Accent.a300)

                    if activePeptides.count > 1 {
                        Picker("Peptide", selection: selectedBinding) {
                            ForEach(sortedActivePeptides) { peptide in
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

                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Amount")
                                .font(PBType.mono(10, weight: .heavy))
                                .tracking(0.9)
                                .foregroundColor(PB.Text.secondary)
                            TextField("Amount", text: $amount)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Unit")
                                .font(PBType.mono(10, weight: .heavy))
                                .tracking(0.9)
                                .foregroundColor(PB.Text.secondary)
                            Picker("Unit", selection: $unit) {
                                ForEach(StackEntryCatalog.doseUnits, id: \.self) { unit in
                                    Text(unit).tag(unit)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(PB.Accent.a300)
                        }
                    }

                    if let validationError = doseInput.validationError {
                        Text(validationError)
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Semantic.warn)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Administration route")
                            .font(PBType.mono(10, weight: .heavy))
                            .tracking(0.9)
                            .foregroundColor(PB.Text.secondary)
                        Picker("Administration route", selection: $route) {
                            ForEach(routeOptions, id: \.self) { option in
                                Text(option).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(PB.Accent.a300)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text(siteFieldTitle)
                            .font(PBType.mono(10, weight: .heavy))
                            .tracking(0.9)
                            .foregroundColor(PB.Text.secondary)
                        Picker(siteFieldTitle, selection: $selectedContext) {
                            ForEach(contextOptions, id: \.self) { option in
                                Text(option).tag(option)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(PB.Accent.a300)
                        Text(siteFieldHelp)
                            .font(PBType.sans(11))
                            .foregroundColor(PB.Text.tertiary)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if selectedContext == "Other" {
                        TextField("Custom site or context", text: $customContext)
                            .textFieldStyle(.roundedBorder)
                    }

                    TextField("Note (optional)", text: $notes)
                        .textFieldStyle(.roundedBorder)

                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "trash")
                            Text("Delete log entry")
                        }
                        .font(PBType.sans(15, weight: .semibold))
                        .foregroundColor(PB.Semantic.err)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 46)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous)
                                .fill(PB.Semantic.err.opacity(0.12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: PB.Radius.md, style: .continuous)
                                        .stroke(PB.Semantic.err.opacity(0.28), lineWidth: 1)
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(PB.Space.s4)
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .confirmationDialog(
                "Delete this log entry?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete log entry", role: .destructive) {
                    onDelete()
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently removes the selected dose log from your history.")
            }
            .onChange(of: selectedID) {
                resetDefaultsForSelectedPeptide()
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(PB.Text.secondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        guard let selectedPeptide else { return }
                        onSave(
                            selectedPeptide,
                            doseInput.formattedDose,
                            route,
                            logDate,
                            selectedContextValue,
                            notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes
                        )
                        dismiss()
                    }
                    .disabled(selectedPeptide == nil || !doseInput.isReadyToSave)
                    .foregroundColor(doseInput.isReadyToSave ? PB.Accent.a300 : PB.Text.tertiary)
                }
            }
        }
    }

    private var selectedContextValue: String? {
        if selectedContext == "Not specified" { return nil }
        if selectedContext == "Other" {
            let trimmed = customContext.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        return selectedContext
    }

    private func resetDefaultsForSelectedPeptide() {
        guard let selectedPeptide else { return }
        let display = JourneyAmountDisplay.make(
            amount: selectedPeptide.dosage,
            fallbackUnit: Self.fallbackUnit(for: selectedPeptide) ?? RouteDisplayName.defaultUnit(for: selectedPeptide.route)
        )
        amount = display.amount == "—" ? amount : display.amount
        if !display.unit.isEmpty {
            unit = display.unit
        }
        route = RouteDisplayName.make(selectedPeptide.route)
        selectedContext = "Not specified"
        customContext = ""
    }

    private static func fallbackUnit(for active: ActivePeptide) -> String? {
        if let supplyUnit = active.supplyUnit, !supplyUnit.isEmpty {
            return supplyUnit
        }
        let display = JourneyAmountDisplay.make(
            amount: active.dosage,
            fallbackUnit: RouteDisplayName.defaultUnit(for: active.route)
        )
        return display.unit.isEmpty ? nil : display.unit
    }

    private static func siteState(for rawSite: String?, route: String) -> (selected: String, custom: String) {
        let trimmed = rawSite?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else { return ("Not specified", "") }
        let options = LogEntrySiteOptions.options(for: route)
        if options.contains(trimmed) {
            return (trimmed, "")
        }
        return ("Other", trimmed)
    }
}

private struct SupplementPlanWizardView: View {
    let onCreate: (TrackableItem, DosePlan) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var wizardStepIndex = 0
    @State private var itemSource: TrackerItemSource = .manual
    @State private var selectedDexSlug = "semaglutide"
    @State private var manualName = ""
    @State private var itemType: TrackableItemType = .supplement
    @State private var doseAmount = ""
    @State private var doseUnit = "mg"
    @State private var customDoseUnit = ""
    @State private var route = "Oral"
    @State private var selectedInjectionSite = "Not specified"
    @State private var customInjectionSite = ""
    @State private var scheduleType: DoseScheduleType = .daily
    @State private var intervalDays = 3
    @State private var selectedWeekdays: Set<Int> = [2]
    @State private var startDate = Date.now
    @State private var durationMode: DurationMode = .weeks
    @State private var durationWeeks = 8
    @State private var durationMonths = 6
    @State private var occurrenceLimit = 12
    @State private var endDate = Calendar.current.date(byAdding: .weekOfYear, value: 8, to: .now) ?? .now
    @State private var reminderTime = Date.now
    @State private var notificationsEnabled = true
    @State private var notes = ""

    init(initialTemplate: TrackerPlanTemplate? = nil, onCreate: @escaping (TrackableItem, DosePlan) -> Void) {
        self.onCreate = onCreate
        if let template = initialTemplate {
            _itemSource = State(initialValue: template.itemSource)
            _selectedDexSlug = State(initialValue: template.dexSlug ?? "semaglutide")
            _manualName = State(initialValue: template.itemSource == .manual ? template.name : "")
            _itemType = State(initialValue: template.itemType)
            _doseAmount = State(initialValue: template.doseAmount)
            _doseUnit = State(initialValue: Self.doseUnitOptions.contains(template.doseUnit) ? template.doseUnit : Self.customDoseUnitTag)
            _customDoseUnit = State(initialValue: Self.doseUnitOptions.contains(template.doseUnit) ? "" : template.doseUnit)
            _route = State(initialValue: template.route)
            _selectedInjectionSite = State(initialValue: "Not specified")
            _customInjectionSite = State(initialValue: "")
            _scheduleType = State(initialValue: template.scheduleType)
            _intervalDays = State(initialValue: template.intervalDays)
            _selectedWeekdays = State(initialValue: template.selectedWeekdays)
            _reminderTime = State(initialValue: Self.date(hour: template.reminderHour, minute: template.reminderMinute))
        }
    }

    private enum DurationMode: String, CaseIterable, Identifiable {
        case weeks = "Weeks"
        case months = "Months"
        case endDate = "End date"
        case occurrences = "Doses"
        case rolling = "No end"
        var id: String { rawValue }
    }

    private static let customDoseUnitTag = "__custom_unit__"
    private static let doseUnitOptions = ["mg", "mcg", "IU", "ml", "tablet", "capsule", "drops", "scoops", "g"]
    private static let wizardSteps = ["Item", "Schedule", "Review"]

    private static func date(hour: Int, minute: Int) -> Date {
        var components = Calendar.current.dateComponents([.year, .month, .day], from: .now)
        components.hour = hour
        components.minute = minute
        return Calendar.current.date(from: components) ?? .now
    }

    private var dexOptions: [Peptide] {
        SupplementPlanPickerOptions.dexPeptides(from: PeptideCatalog.build())
    }

    private var selectedDexPeptide: Peptide? {
        dexOptions.first { $0.slug == selectedDexSlug } ?? dexOptions.first
    }

    private var itemName: String {
        if itemType == .peptide, itemSource == .catalog {
            return selectedDexPeptide?.name ?? "Semaglutide"
        }
        return manualName.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var resolvedDoseUnit: String {
        if doseUnit == Self.customDoseUnitTag {
            return customDoseUnit.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return doseUnit
    }

    private var siteOptions: [String] {
        LogEntrySiteOptions.options(for: route)
    }

    private var routeUsesInjectionSites: Bool {
        let lowercasedRoute = route.lowercased()
        return lowercasedRoute.contains("injection") || lowercasedRoute.contains("sc") || lowercasedRoute.contains("im")
    }

    private var sitePickerTitle: String {
        routeUsesInjectionSites ? "Default injection site" : "Default site / context"
    }

    private var resolvedInjectionSite: String? {
        if selectedInjectionSite == "Other" {
            let trimmed = customInjectionSite.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        if selectedInjectionSite == "Not specified" {
            return nil
        }
        return selectedInjectionSite
    }

    private var manualNamePlaceholder: String {
        switch itemType {
        case .peptide:
            "BPC-157, Semaglutide, custom peptide..."
        case .trtHormone:
            "Testosterone, HCG, thyroid medicine..."
        case .supplement:
            "Creatine, Vitamin D, Magnesium..."
        case .medication:
            "Metformin, Finasteride, prescribed medicine..."
        case .other:
            "Anything else you want to track..."
        }
    }

    private var reminderComponents: DateComponents {
        Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
    }

    private var previewPlan: DosePlan {
        DosePlan(
            planID: "preview",
            itemName: itemName.isEmpty ? "Item" : itemName,
            itemTypeRaw: itemType.rawValue,
            doseAmount: doseAmount,
            doseUnit: resolvedDoseUnit,
            route: route,
            injectionSite: resolvedInjectionSite,
            scheduleTypeRaw: scheduleType.rawValue,
            intervalDays: intervalDays,
            selectedWeekdays: Array(selectedWeekdays).sorted(),
            startDate: startDate,
            endDate: durationMode == .endDate ? endDate : nil,
            durationWeeks: durationMode == .weeks ? durationWeeks : nil,
            durationMonths: durationMode == .months ? durationMonths : nil,
            occurrenceLimit: durationMode == .occurrences ? occurrenceLimit : nil,
            reminderHour: reminderComponents.hour ?? 8,
            reminderMinute: reminderComponents.minute ?? 0,
            notificationEnabled: notificationsEnabled,
            notes: notes.isEmpty ? nil : notes
        )
    }

    private var previewCount: Int {
        SupplementScheduleGenerator.entries(for: previewPlan).count
    }

    private var normalizedDoseAmount: String {
        doseAmount.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasValidDoseAmount: Bool {
        guard let value = Double(normalizedDoseAmount) else { return false }
        return value > 0 && value < 10_000
    }

    private var canCompleteItemStep: Bool {
        !itemName.isEmpty && hasValidDoseAmount && !resolvedDoseUnit.isEmpty
    }

    private var canContinueCurrentStep: Bool {
        switch wizardStepIndex {
        case 0:
            canCompleteItemStep
        case 1:
            previewCount > 0
        default:
            canCreate
        }
    }

    private var continueDisabledReason: String? {
        guard !canContinueCurrentStep else { return nil }
        switch wizardStepIndex {
        case 0:
            if itemName.isEmpty { return "Add the item name first." }
            if !hasValidDoseAmount { return "Enter a dose amount above zero." }
            if resolvedDoseUnit.isEmpty { return "Choose or enter a unit." }
            return "Complete the item and dose first."
        case 1:
            return "Adjust the schedule so it creates at least one diary entry."
        default:
            return "Complete the plan before creating diary entries."
        }
    }

    private var canCreate: Bool {
        !itemName.isEmpty
            && hasValidDoseAmount
            && !resolvedDoseUnit.isEmpty
            && previewCount > 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    wizardProgress
                    activeWizardPage
                }
                .padding(PB.Space.s4)
                .padding(.bottom, 110)
            }
            .background(
                LinearGradient(
                    colors: [PB.Tracker.navyTop, PB.Surface.bg1, PB.Surface.bg0],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Create plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 8) {
                    if let continueDisabledReason {
                        Text(continueDisabledReason)
                            .font(PBType.sans(12, weight: .semibold))
                            .foregroundColor(PB.Text.tertiary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    HStack(spacing: 10) {
                        if wizardStepIndex > 0 {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    wizardStepIndex -= 1
                                }
                            } label: {
                                Text("Back")
                                    .font(PBType.sans(15, weight: .heavy))
                                    .foregroundColor(PB.Text.primary)
                                    .frame(width: 86, height: 52)
                                    .background(RoundedRectangle(cornerRadius: PB.Radius.button).fill(PB.Surface.bg3))
                            }
                            .buttonStyle(.plain)
                        }

                        Button {
                            guard canContinueCurrentStep else { return }
                            if wizardStepIndex == Self.wizardSteps.count - 1 {
                                createPlan()
                            } else {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    wizardStepIndex += 1
                                }
                            }
                        } label: {
                            Text(wizardStepIndex == Self.wizardSteps.count - 1 ? "Create \(previewCount) planned doses" : "Continue")
                                .font(PBType.sans(15, weight: .heavy))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 52)
                                .background(RoundedRectangle(cornerRadius: PB.Radius.button).fill(canContinueCurrentStep ? PB.Tracker.electricBlue : PB.Surface.bg5))
                        }
                        .buttonStyle(.plain)
                        .disabled(!canContinueCurrentStep)
                        .opacity(canContinueCurrentStep ? 1 : 0.58)
                    }
                }
                .padding(.horizontal, PB.Space.s4)
                .padding(.vertical, 12)
                .background(PB.Surface.bg1.opacity(0.92))
            }
        }
        .onAppear {
            if !dexOptions.contains(where: { $0.slug == selectedDexSlug }), let first = dexOptions.first {
                selectedDexSlug = first.slug
            }
        }
        .onChange(of: route) {
            normalizeSiteSelection()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Create a plan")
                .font(PBType.sans(27, weight: .heavy))
                .foregroundColor(PB.Text.primary)
            Text("Pick what you track, set the schedule, then the diary fills itself.")
                .font(PBType.sans(14))
                .foregroundColor(PB.Text.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var wizardProgress: some View {
        HStack(spacing: 0) {
            ForEach(Array(Self.wizardSteps.enumerated()), id: \.offset) { index, title in
                Button {
                    guard index <= wizardStepIndex || canCreate else { return }
                    withAnimation(.easeInOut(duration: 0.2)) {
                        wizardStepIndex = index
                    }
                } label: {
                    VStack(spacing: 7) {
                        Text(title)
                            .font(PBType.sans(11, weight: .heavy))
                            .foregroundColor(index == wizardStepIndex ? PB.Text.primary : PB.Text.tertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Capsule()
                            .fill(index <= wizardStepIndex ? PB.Tracker.electricBlue : PB.Surface.bg5)
                            .frame(height: 3)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var activeWizardPage: some View {
        switch wizardStepIndex {
        case 0:
            wizardCard("1. Add your item", subtitle: "Search or enter what you want this plan to track.") {
                itemSection
                doseSection
                suggestedPlansSection
            }
        case 1:
            wizardCard("2. Set your schedule", subtitle: "Choose how often, how long, and when reminders should fire.") {
                scheduleSection
                durationSection
                reminderSection
            }
        default:
            wizardCard("3. Review", subtitle: "Check the plan before it creates diary entries.") {
                reviewSection
            }
        }
    }

    private func wizardCard<Content: View>(
        _ title: String,
        subtitle: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(PBType.sans(22, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                Text(subtitle)
                    .font(PBType.sans(13))
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            content()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.modal)
                .fill(PB.Surface.bg3.opacity(0.84))
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.modal).stroke(PB.Hairline.strong, lineWidth: 1))
        )
    }

    private var suggestedPlansSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Suggested starters")
                .font(PBType.sans(15, weight: .heavy))
                .foregroundColor(PB.Text.primary)

            VStack(spacing: 8) {
                ForEach(TrackerPlanTemplate.popular) { template in
                    Button {
                        applyTemplate(template)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: template.icon)
                                .font(.system(size: 15, weight: .heavy))
                                .foregroundColor(template.tint)
                                .frame(width: 36, height: 36)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(template.tint.opacity(0.16))
                                )
                            VStack(alignment: .leading, spacing: 2) {
                                Text(template.title)
                                    .font(PBType.sans(14, weight: .heavy))
                                    .foregroundColor(PB.Text.primary)
                                Text(template.subtitle)
                                    .font(PBType.sans(12))
                                    .foregroundColor(PB.Text.secondary)
                            }
                            Spacer()
                            Image(systemName: "plus")
                                .font(.system(size: 13, weight: .heavy))
                                .foregroundColor(.white)
                                .frame(width: 28, height: 28)
                                .background(Circle().fill(PB.Tracker.electricBlue))
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: PB.Radius.md)
                                .fill(PB.Surface.bg4.opacity(0.7))
                                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.top, 2)
    }

    private var itemSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Type", selection: $itemType) {
                ForEach(TrackableItemType.allCases) { type in
                    Label(type.label, systemImage: type.icon).tag(type)
                }
            }
            .pickerStyle(.menu)
            .tint(PB.Accent.a300)

            if itemType == .peptide {
                Picker("Peptide source", selection: $itemSource) {
                    ForEach(TrackerItemSource.allCases) { source in
                        Text(source.rawValue).tag(source)
                    }
                }
                .pickerStyle(.segmented)

                if itemSource == .catalog {
                    Picker("Choose peptide", selection: $selectedDexSlug) {
                        ForEach(dexOptions) { peptide in
                            Text(peptide.name).tag(peptide.slug)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(PB.Accent.a300)
                } else {
                    TextField(manualNamePlaceholder, text: $manualName)
                        .textFieldStyle(.roundedBorder)
                }
            } else {
                TextField(manualNamePlaceholder, text: $manualName)
                    .textFieldStyle(.roundedBorder)
            }

            Text("Choose Dex only for peptides already in the library. Supplements, medicines, hormones, and anything else can be tracked by name.")
                .font(PBType.sans(11))
                .foregroundColor(PB.Text.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onChange(of: itemType) { _, newType in
            if newType != .peptide {
                itemSource = .manual
            }
        }
    }

    private var doseSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                TextField("Amount", text: $doseAmount)
                    .keyboardType(.decimalPad)
                    .textFieldStyle(.roundedBorder)
                Picker("Unit", selection: $doseUnit) {
                    ForEach(Self.doseUnitOptions, id: \.self) {
                        Text($0).tag($0)
                    }
                    Text("Custom unit").tag(Self.customDoseUnitTag)
                }
                .pickerStyle(.menu)
                .tint(PB.Accent.a300)
            }
            if doseUnit == Self.customDoseUnitTag {
                TextField("Unit, e.g. pumps, sprays, sachets...", text: $customDoseUnit)
                    .textFieldStyle(.roundedBorder)
            }
            Picker("Route / method", selection: $route) {
                ForEach(["Oral", "SC injection", "IM injection", "Topical", "Nasal", "Other"], id: \.self) {
                    Text($0).tag($0)
                }
            }
            .pickerStyle(.menu)
            .tint(PB.Accent.a300)
            Picker(sitePickerTitle, selection: $selectedInjectionSite) {
                ForEach(siteOptions, id: \.self) {
                    Text($0).tag($0)
                }
            }
            .pickerStyle(.menu)
            .tint(PB.Accent.a300)
            Text(routeUsesInjectionSites ? "Saved on each scheduled dose so injection-site rotation stays visible in the diary." : "Optional context saved with each scheduled entry.")
                .font(PBType.sans(11))
                .foregroundColor(PB.Text.tertiary)
                .fixedSize(horizontal: false, vertical: true)
            if selectedInjectionSite == "Other" {
                TextField("Site or context, e.g. left abdomen...", text: $customInjectionSite)
                    .textFieldStyle(.roundedBorder)
            }
            TextField("Notes optional", text: $notes)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Schedule", selection: $scheduleType) {
                ForEach(DoseScheduleType.allCases) { type in
                    Text(type.label).tag(type)
                }
            }
            .pickerStyle(.segmented)

            if scheduleType == .everyNDays {
                Stepper("Every \(intervalDays) days", value: $intervalDays, in: 2...30)
                    .font(PBType.bodySmall)
            }

            if scheduleType == .weekly {
                HStack(spacing: 7) {
                    ForEach(1...7, id: \.self) { weekday in
                        weekdayChip(weekday)
                    }
                }
            }
        }
    }

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Duration", selection: $durationMode) {
                ForEach(DurationMode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            switch durationMode {
            case .weeks:
                Stepper("\(durationWeeks) weeks", value: $durationWeeks, in: 1...52)
                    .font(PBType.bodySmall)
            case .months:
                Stepper("\(durationMonths) months", value: $durationMonths, in: 1...24)
                    .font(PBType.bodySmall)
            case .endDate:
                DatePicker("End date", selection: $endDate, in: startDate..., displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .tint(PB.Accent.a300)
            case .occurrences:
                Stepper("\(occurrenceLimit) occurrences", value: $occurrenceLimit, in: 1...365)
                    .font(PBType.bodySmall)
            case .rolling:
                Text("No fixed end date. We'll generate the next 90 days and keep the plan active.")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            DatePicker("Start date", selection: $startDate, displayedComponents: .date)
                .datePickerStyle(.compact)
                .tint(PB.Accent.a300)
        }
    }

    private var reminderSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle("Notifications", isOn: $notificationsEnabled)
                .tint(PB.Accent.a300)
            DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                .datePickerStyle(.compact)
                .tint(PB.Accent.a300)
            Text("Notifications are reminders, not medical instructions.")
                .font(PBType.sans(11))
                .foregroundColor(PB.Text.tertiary)
        }
    }

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(previewPlan.plainEnglishSummary())
                .font(PBType.sans(14, weight: .heavy))
                .foregroundColor(PB.Text.primary)
                .fixedSize(horizontal: false, vertical: true)
            Text("This will add \(previewCount) planned entries to your diary/calendar.")
                .font(PBType.bodySmall)
                .foregroundColor(PB.Accent.a300)
            Text("This tracker is for logging and reminders. It does not provide medical advice. For prescription medicines, TRT, or medical treatments, consult a qualified clinician.")
                .font(PBType.sans(11))
                .foregroundColor(PB.Text.tertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func wizardStep<Content: View>(_ number: String, _ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(number)
                    .font(PBType.mono(10, weight: .heavy))
                    .foregroundColor(PB.Surface.bg0)
                    .frame(width: 28, height: 24)
                    .background(RoundedRectangle(cornerRadius: PB.Radius.xs).fill(PB.Accent.a300))
                Text(title)
                    .font(PBType.sans(15, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
            }
            content()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func weekdayChip(_ weekday: Int) -> some View {
        let label = Calendar.current.veryShortWeekdaySymbols[weekday - 1]
        let isOn = selectedWeekdays.contains(weekday)
        return Button {
            if isOn, selectedWeekdays.count > 1 {
                selectedWeekdays.remove(weekday)
            } else {
                selectedWeekdays.insert(weekday)
            }
        } label: {
            Text(label)
                .font(PBType.mono(11, weight: .heavy))
                .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.secondary)
                .frame(width: PB.Space.s7 + 2, height: PB.Space.s7 - 2)
                .background(
                    Capsule()
                        .fill(isOn ? PB.Accent.a300 : PB.Surface.bg4)
                        .overlay(Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                )
        }
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
        .buttonStyle(.plain)
        .accessibilityLabel("\(isOn ? "Remove" : "Add") \(label) schedule day")
    }

    private func applyTemplate(_ template: TrackerPlanTemplate) {
        itemType = template.itemType
        itemSource = template.itemSource
        selectedDexSlug = template.dexSlug ?? selectedDexSlug
        manualName = template.itemSource == .manual ? template.name : ""
        doseAmount = template.doseAmount
        if Self.doseUnitOptions.contains(template.doseUnit) {
            doseUnit = template.doseUnit
            customDoseUnit = ""
        } else {
            doseUnit = Self.customDoseUnitTag
            customDoseUnit = template.doseUnit
        }
        route = template.route
        selectedInjectionSite = "Not specified"
        customInjectionSite = ""
        scheduleType = template.scheduleType
        intervalDays = template.intervalDays
        selectedWeekdays = template.selectedWeekdays
        reminderTime = Self.date(hour: template.reminderHour, minute: template.reminderMinute)
    }

    private func normalizeSiteSelection() {
        guard !siteOptions.contains(selectedInjectionSite) else { return }
        selectedInjectionSite = "Not specified"
        customInjectionSite = ""
    }

    private func createPlan() {
        let itemID = UUID().uuidString
        let item = TrackableItem(
            itemID: itemID,
            name: itemName,
            typeRaw: itemType.rawValue,
            notes: notes.isEmpty ? nil : notes,
            defaultDoseAmount: doseAmount,
            defaultUnit: resolvedDoseUnit,
            route: route
        )
        let plan = DosePlan(
            itemID: itemID,
            itemName: itemName,
            itemTypeRaw: itemType.rawValue,
            doseAmount: doseAmount,
            doseUnit: resolvedDoseUnit,
            route: route,
            injectionSite: resolvedInjectionSite,
            scheduleTypeRaw: scheduleType.rawValue,
            intervalDays: intervalDays,
            selectedWeekdays: Array(selectedWeekdays).sorted(),
            startDate: startDate,
            endDate: durationMode == .endDate ? endDate : nil,
            durationWeeks: durationMode == .weeks ? durationWeeks : nil,
            durationMonths: durationMode == .months ? durationMonths : nil,
            occurrenceLimit: durationMode == .occurrences ? occurrenceLimit : nil,
            reminderHour: reminderComponents.hour ?? 8,
            reminderMinute: reminderComponents.minute ?? 0,
            notificationEnabled: notificationsEnabled,
            notes: notes.isEmpty ? nil : notes
        )
        onCreate(item, plan)
        dismiss()
    }
}

private struct ScheduledEntryNoteSheet: View {
    let entry: ScheduledDoseEntry
    let onSave: (String?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var note: String

    init(entry: ScheduledDoseEntry, onSave: @escaping (String?) -> Void) {
        self.entry = entry
        self.onSave = onSave
        _note = State(initialValue: entry.userNote ?? "")
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Text(entry.itemName)
                    .font(PBType.sans(24, weight: .heavy))
                    .foregroundColor(PB.Text.primary)
                Text("Track how you feel: current weight, side effects, goals, workout, appetite, sleep, mood, or anything useful.")
                    .font(PBType.bodySmall)
                    .foregroundColor(PB.Text.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                TextEditor(text: $note)
                    .frame(minHeight: 150)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(RoundedRectangle(cornerRadius: PB.Radius.sm).fill(PB.Surface.bg3))
                    .foregroundColor(PB.Text.primary)
                Spacer()
            }
            .padding(PB.Space.s4)
            .background(PB.Surface.bg1.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave(trimmed.isEmpty ? nil : trimmed)
                        dismiss()
                    }
                }
            }
        }
    }
}

private enum EditDurationMode: String, CaseIterable, Identifiable {
    case weeks = "Weeks"
    case months = "Months"
    case endDate = "Until"
    case occurrences = "Doses"
    case rolling = "No end"

    var id: String { rawValue }

    static func make(for plan: DosePlan) -> EditDurationMode {
        if plan.durationMonths != nil { return .months }
        if plan.occurrenceLimit != nil { return .occurrences }
        if plan.endDate != nil { return .endDate }
        if plan.durationWeeks != nil { return .weeks }
        return .rolling
    }
}

private struct EditDosePlanSheet: View {
    let plan: DosePlan
    let onSave: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var doseAmount: String
    @State private var doseUnit: String
    @State private var customDoseUnit: String
    @State private var route: String
    @State private var selectedInjectionSite: String
    @State private var customInjectionSite: String
    @State private var scheduleType: DoseScheduleType
    @State private var intervalDays: Int
    @State private var selectedWeekdays: Set<Int>
    @State private var durationMode: EditDurationMode
    @State private var durationWeeks: Int
    @State private var durationMonths: Int
    @State private var endDate: Date
    @State private var occurrenceLimit: Int
    @State private var reminderTime: Date
    @State private var notificationsEnabled: Bool
    @State private var notes: String

    private static let customDoseUnitTag = "__custom_unit__"
    private static let doseUnitOptions = ["mg", "mcg", "IU", "ml", "tablet", "capsule", "drops", "scoops", "g"]

    init(plan: DosePlan, onSave: @escaping () -> Void) {
        self.plan = plan
        self.onSave = onSave
        _doseAmount = State(initialValue: plan.doseAmount)
        if Self.doseUnitOptions.contains(plan.doseUnit) {
            _doseUnit = State(initialValue: plan.doseUnit)
            _customDoseUnit = State(initialValue: "")
        } else {
            _doseUnit = State(initialValue: Self.customDoseUnitTag)
            _customDoseUnit = State(initialValue: plan.doseUnit)
        }
        _route = State(initialValue: plan.route ?? "Oral")
        let siteState = Self.siteState(for: plan.injectionSite, route: plan.route ?? "Oral")
        _selectedInjectionSite = State(initialValue: siteState.selected)
        _customInjectionSite = State(initialValue: siteState.custom)
        _scheduleType = State(initialValue: plan.scheduleType)
        _intervalDays = State(initialValue: plan.intervalDays)
        _selectedWeekdays = State(initialValue: Set(plan.selectedWeekdays.isEmpty ? [Calendar.current.component(.weekday, from: plan.startDate)] : plan.selectedWeekdays))
        _durationMode = State(initialValue: EditDurationMode.make(for: plan))
        _durationWeeks = State(initialValue: plan.durationWeeks ?? 8)
        _durationMonths = State(initialValue: plan.durationMonths ?? 6)
        _endDate = State(initialValue: plan.endDate ?? Calendar.current.date(byAdding: .weekOfYear, value: 8, to: plan.startDate) ?? .now)
        _occurrenceLimit = State(initialValue: plan.occurrenceLimit ?? 12)
        var components = DateComponents()
        components.hour = plan.reminderHour
        components.minute = plan.reminderMinute
        _reminderTime = State(initialValue: Calendar.current.date(from: components) ?? .now)
        _notificationsEnabled = State(initialValue: plan.notificationEnabled)
        _notes = State(initialValue: plan.notes ?? "")
    }

    private var resolvedDoseUnit: String {
        if doseUnit == Self.customDoseUnitTag {
            return customDoseUnit.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return doseUnit
    }

    private var siteOptions: [String] {
        LogEntrySiteOptions.options(for: route)
    }

    private var resolvedInjectionSite: String? {
        if selectedInjectionSite == "Other" {
            let trimmed = customInjectionSite.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? nil : trimmed
        }
        if selectedInjectionSite == "Not specified" {
            return nil
        }
        return selectedInjectionSite
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PB.Space.s4) {
                    Text(plan.itemName)
                        .font(PBType.sans(26, weight: .heavy))
                        .foregroundColor(PB.Text.primary)
                    Text("Edit the user-entered plan. Saved changes regenerate future planned entries and refresh reminder notifications.")
                        .font(PBType.bodySmall)
                        .foregroundColor(PB.Text.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    editCard("Dose") {
                        HStack(spacing: 10) {
                            TextField("Amount", text: $doseAmount)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(.roundedBorder)
                            Picker("Unit", selection: $doseUnit) {
                                ForEach(Self.doseUnitOptions, id: \.self) {
                                    Text($0).tag($0)
                                }
                                Text("Custom unit").tag(Self.customDoseUnitTag)
                            }
                            .pickerStyle(.menu)
                            .tint(PB.Accent.a300)
                        }
                        if doseUnit == Self.customDoseUnitTag {
                            TextField("Unit, e.g. pumps, sprays, sachets...", text: $customDoseUnit)
                                .textFieldStyle(.roundedBorder)
                        }
                        Picker("Route", selection: $route) {
                            ForEach(["Oral", "SC injection", "IM injection", "Topical", "Nasal", "Other"], id: \.self) {
                                Text($0).tag($0)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(PB.Accent.a300)
                        Picker("Default site / context", selection: $selectedInjectionSite) {
                            ForEach(siteOptions, id: \.self) {
                                Text($0).tag($0)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(PB.Accent.a300)
                        if selectedInjectionSite == "Other" {
                            TextField("Site or context, e.g. left abdomen...", text: $customInjectionSite)
                                .textFieldStyle(.roundedBorder)
                        }
                    }

                    editCard("Schedule") {
                        Picker("Schedule", selection: $scheduleType) {
                            ForEach(DoseScheduleType.allCases) { type in
                                Text(type.label).tag(type)
                            }
                        }
                        .pickerStyle(.segmented)
                        if scheduleType == .everyNDays {
                            Stepper("Every \(intervalDays) days", value: $intervalDays, in: 2...30)
                        }
                        if scheduleType == .weekly {
                            HStack(spacing: 7) {
                                ForEach(1...7, id: \.self) { weekday in
                                    weekdayChip(weekday)
                                }
                            }
                        }
                        Picker("Duration", selection: $durationMode) {
                            ForEach(EditDurationMode.allCases) { mode in
                                Text(mode.rawValue).tag(mode)
                            }
                        }
                        .pickerStyle(.segmented)
                        switch durationMode {
                        case .weeks:
                            Stepper("Duration \(durationWeeks) weeks", value: $durationWeeks, in: 1...52)
                        case .months:
                            Stepper("Duration \(durationMonths) months", value: $durationMonths, in: 1...24)
                        case .endDate:
                            DatePicker("End date", selection: $endDate, in: plan.startDate..., displayedComponents: .date)
                                .datePickerStyle(.compact)
                                .tint(PB.Accent.a300)
                        case .occurrences:
                            Stepper("\(occurrenceLimit) occurrences", value: $occurrenceLimit, in: 1...365)
                        case .rolling:
                            Text("No fixed end date. The tracker keeps a rolling 90-day schedule.")
                                .font(PBType.bodySmall)
                                .foregroundColor(PB.Text.secondary)
                        }
                    }

                    editCard("Reminder") {
                        Toggle("Notifications", isOn: $notificationsEnabled)
                            .tint(PB.Accent.a300)
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.compact)
                            .tint(PB.Accent.a300)
                        TextField("Notes optional", text: $notes)
                            .textFieldStyle(.roundedBorder)
                    }
                }
                .padding(PB.Space.s4)
                .padding(.bottom, 92)
            }
            .background(PB.Surface.bg1.ignoresSafeArea())
            .navigationTitle("Edit plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(doseAmount.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || resolvedDoseUnit.isEmpty)
                }
            }
            .onChange(of: route) { _, _ in
                normalizeSiteSelection()
            }
        }
    }

    private func editCard<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(PBType.sans(15, weight: .heavy))
                .foregroundColor(PB.Text.primary)
            content()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: PB.Radius.md)
                .fill(PB.Surface.bg3)
                .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
        )
    }

    private func weekdayChip(_ weekday: Int) -> some View {
        let label = Calendar.current.veryShortWeekdaySymbols[weekday - 1]
        let isOn = selectedWeekdays.contains(weekday)
        return Button {
            if isOn, selectedWeekdays.count > 1 {
                selectedWeekdays.remove(weekday)
            } else {
                selectedWeekdays.insert(weekday)
            }
        } label: {
            Text(label)
                .font(PBType.mono(11, weight: .heavy))
                .foregroundColor(isOn ? PB.Surface.bg0 : PB.Text.secondary)
                .frame(width: PB.Space.s7 + 2, height: PB.Space.s7 - 2)
                .background(
                    Capsule()
                        .fill(isOn ? PB.Accent.a300 : PB.Surface.bg4)
                        .overlay(Capsule().stroke(isOn ? Color.clear : PB.Hairline.regular, lineWidth: 1))
                )
        }
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
        .buttonStyle(.plain)
        .accessibilityLabel("\(isOn ? "Remove" : "Add") \(label) schedule day")
    }

    private func normalizeSiteSelection() {
        guard !siteOptions.contains(selectedInjectionSite) else { return }
        selectedInjectionSite = "Not specified"
        customInjectionSite = ""
    }

    private static func siteState(for rawSite: String?, route: String) -> (selected: String, custom: String) {
        let trimmed = rawSite?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else { return ("Not specified", "") }
        let options = LogEntrySiteOptions.options(for: route)
        if options.contains(trimmed) {
            return (trimmed, "")
        }
        return ("Other", trimmed)
    }

    private func save() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: reminderTime)
        plan.doseAmount = doseAmount
        plan.doseUnit = resolvedDoseUnit
        plan.route = route
        plan.injectionSite = resolvedInjectionSite
        plan.scheduleType = scheduleType
        plan.intervalDays = max(1, intervalDays)
        plan.selectedWeekdays = Array(selectedWeekdays).sorted()
        plan.durationWeeks = durationMode == .weeks ? durationWeeks : nil
        plan.durationMonths = durationMode == .months ? durationMonths : nil
        plan.occurrenceLimit = durationMode == .occurrences ? occurrenceLimit : nil
        plan.endDate = durationMode == .endDate ? endDate : nil
        plan.reminderHour = components.hour ?? plan.reminderHour
        plan.reminderMinute = components.minute ?? plan.reminderMinute
        plan.notificationEnabled = notificationsEnabled
        plan.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes
        plan.updatedAt = .now
        onSave()
        dismiss()
    }
}

private enum LogEntrySiteOptions {
    static func options(for route: String) -> [String] {
        let route = route.lowercased()
        if route.contains("oral") {
            return ["Not specified", "Morning", "Evening", "With meal", "Without meal", "Other"]
        }
        if route.contains("nasal") {
            return ["Not specified", "Left nostril", "Right nostril", "Other"]
        }
        if route.contains("topical") {
            return ["Not specified", "Face", "Scalp", "Body", "Other"]
        }
        return [
            "Not specified",
            "Left Abdomen",
            "Right Abdomen",
            "Left Outer Thigh",
            "Right Outer Thigh",
            "Left Deltoid",
            "Right Deltoid",
            "Left Upper Glute",
            "Right Upper Glute",
            "Other"
        ]
    }
}
