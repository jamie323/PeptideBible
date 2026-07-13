import SwiftUI

// MARK: - PeptideDetail helper views (extracted from the pre-redesign view)
//
// LockedPeptideView, AddToStackSheet, and AddedToStackToast live here so they
// continue to compile independently of the redesigned PeptideDetailView.
// They still use the legacy PB* theme tokens; migration to the new PB.*
// namespace is tracked separately.

// MARK: - Locked peptide (paywall preview)

struct LockedPeptideView: View {
    let peptide: Peptide
    let onUnlock: () -> Void
    @State private var shimmer = false

    var body: some View {
        ScrollView {
            VStack(spacing: PB.Space.s6) {
                ZStack {
                    PB.Gradient.bible
                        .opacity(0.95)

                    VStack(spacing: PB.Space.s4) {
                        ZStack {
                            Circle()
                                .fill(Color.white.opacity(0.15))
                                .frame(width: 110, height: 110)
                            Image(systemName: "lock.fill")
                                .font(.system(size: 48, weight: .heavy))
                                .foregroundStyle(PB.Gold.g500)
                                .shadow(color: PB.Gold.g500.opacity(0.7), radius: 16)
                        }

                        HStack(spacing: PB.Space.s1) {
                            Image(systemName: peptide.category.icon)
                                .font(.system(size: 14, weight: .bold))
                            Text(peptide.category.rawValue)
                                .font(PBType.sans(13, weight: .semibold, relativeTo: .footnote))
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, PB.Space.s4)
                        .padding(.vertical, 6)
                        .background(Color.white.opacity(0.2))
                        .clipShape(Capsule())

                        Text(peptide.name)
                            .font(.system(size: 40, weight: .heavy, design: .rounded))
                            .foregroundStyle(.white)

                        Text(peptide.elevatorPitch)
                            .font(PBType.bodySmall)
                            .foregroundStyle(Color.white.opacity(0.9))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding(.vertical, PB.Space.s7)
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal)
                .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xxl))
                .padding(.horizontal)
                .pbShadow(.goldGlow)

                VStack(alignment: .leading, spacing: PB.Space.s2) {
                    HStack(spacing: PB.Space.s2) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(PB.Gold.g500)
                        Text("Inside Peptide Pass")
                            .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                            .foregroundStyle(PB.Gold.g500)
                    }

                    LockedFeatureRow(icon: "text.book.closed.fill", text: "Full profile")
                    LockedFeatureRow(icon: "syringe.fill", text: "Sources linked dose context")
                    LockedFeatureRow(icon: "chart.bar.fill", text: "Evidence, stage, and sources")
                    LockedFeatureRow(icon: "rectangle.stack.fill", text: "Tracker tools")
                }
                .padding(PB.Space.s6)
                .background(PB.Section.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: PB.Radius.xl))
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.xl)
                        .stroke(PB.Gold.g500.opacity(0.4), lineWidth: 1.5)
                )
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PB.Space.s1) {
                    Text("No fake certainty")
                        .font(PBType.sans(17, weight: .semibold, relativeTo: .body))
                        .foregroundStyle(PB.Text.primary)

                    Text("Unsupported details stay locked until reviewed sources exist.")
                        .font(PBType.sans(13, relativeTo: .footnote))
                        .foregroundStyle(PB.Text.secondary)
                }
                .padding(PB.Space.s4)
                .background(PB.Section.cardDarkElevated)
                .clipShape(RoundedRectangle(cornerRadius: PB.Radius.lg))
                .padding(.horizontal)

                VStack(spacing: PB.Space.s2) {
                    Button(action: onUnlock) {
                        HStack {
                            Image(systemName: "lock.open.fill")
                            Text("Unlock with Peptide Pass")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBGoldButtonStyle())

                    Text("App Store pricing shown at checkout")
                        .font(PBType.sans(13, relativeTo: .footnote))
                        .foregroundStyle(PB.Text.tertiary)
                }
                .padding(.horizontal)

                Spacer(minLength: PB.Space.s9)
            }
            .padding(.top, PB.Space.s2)
        }
        .onAppear { shimmer = true }
    }
}

struct LockedFeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: PB.Space.s4) {
            ZStack {
                Circle()
                    .fill(PB.Gold.g500.opacity(0.15))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(PB.Gold.g500)
            }
            Text(text)
                .font(PBType.bodySmall)
                .foregroundStyle(PB.Text.primary)
            Spacer()
        }
    }
}

// MARK: - Add to Stack Sheet

struct AddToStackSheet: View {
    let peptide: Peptide
    let onSave: (ActivePeptide) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var doseAmount: String = ""
    @State private var doseUnit: String = StackEntryCatalog.doseUnits[0]
    @State private var frequency: String = "daily"
    @State private var route: String = ""
    @State private var reminderTime = Date()
    @State private var confirmedSafety = false

    init(peptide: Peptide, onSave: @escaping (ActivePeptide) -> Void) {
        self.peptide = peptide
        self.onSave = onSave
        _doseUnit = State(initialValue: StackEntryCatalog.doseUnitKey(for: peptide.dosage?.typicalDose))
        _frequency = State(initialValue: StackEntryCatalog.frequencyKey(for: peptide.dosage?.frequency))
        _route = State(initialValue: peptide.administrationRoutes.first?.displayName ?? "")
    }

    private var referenceDose: String {
        peptide.dosage?.typicalDose ?? ""
    }

    private var doseInput: StackDoseInput {
        StackDoseInput(amount: doseAmount, unit: doseUnit)
    }

    private var routeOptions: [String] {
        let sourcedRoutes = peptide.administrationRoutes.map(\.displayName)
        return sourcedRoutes.isEmpty ? ["Route not specified"] : sourcedRoutes
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PB.Space.s3) {
                    VStack(alignment: .leading, spacing: PB.Space.s2) {
                        Text("ADD TO TRACKER").pbMicro(color: PB.Accent.a300)
                        Text(peptide.name)
                            .font(PBType.title1)
                            .foregroundColor(PB.Text.primary)

                        PBBadge(text: "Tracker", style: .blue)
                        Text("Log a routine you already follow. Peptide Bible does not recommend doses or protocols.")
                            .font(PBType.bodySmall)
                            .foregroundColor(PB.Text.secondary)
                            .lineSpacing(2)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(PB.Space.s4)
                    .background(cardBackground)

                    VStack(alignment: .leading, spacing: PB.Space.s2) {
                        Text("Entry amount").font(PBType.title2).foregroundColor(PB.Text.primary)

                        HStack(spacing: PB.Space.s2) {
                            TextField("Amount", text: $doseAmount)
                                .keyboardType(.decimalPad)
                                .font(PBType.sans(22, weight: .semibold))
                                .foregroundColor(PB.Text.primary)
                                .padding(.horizontal, PB.Space.s3)
                                .frame(height: 54)
                                .background(
                                    RoundedRectangle(cornerRadius: PB.Radius.md)
                                        .fill(PB.Surface.bg4)
                                        .overlay(RoundedRectangle(cornerRadius: PB.Radius.md).stroke(PB.Hairline.regular, lineWidth: 1))
                                )

                            Menu {
                                ForEach(StackEntryCatalog.doseUnits, id: \.self) { unit in
                                    Button(unit) { doseUnit = unit }
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(doseUnit)
                                        .font(PBType.sans(16, weight: .bold))
                                    Image(systemName: "chevron.up.chevron.down")
                                        .font(.system(size: 10, weight: .bold))
                                }
                                .foregroundColor(PB.Surface.bg0)
                                .frame(width: 92, height: 54)
                                .background(RoundedRectangle(cornerRadius: PB.Radius.md).fill(PB.Accent.a500))
                            }
                            .buttonStyle(.plain)
                        }

                        if let validationError = doseInput.validationError {
                            Label(validationError, systemImage: "exclamationmark.triangle.fill")
                                .font(PBType.bodySmall)
                                .foregroundColor(PB.Semantic.warn)
                        } else if !referenceDose.isEmpty {
                            Text("Source context available in the peptide profile. Enter only details from a plan you already follow.")
                                .font(PBType.bodySmall)
                                .foregroundColor(PB.Text.tertiary)
                                .lineLimit(2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(PB.Space.s4)
                    .background(cardBackground)

                    VStack(alignment: .leading, spacing: PB.Space.s2) {
                        Text("Frequency")
                            .font(PBType.title2)
                            .foregroundColor(PB.Text.primary)

                        LazyVGrid(columns: [.init(.flexible()), .init(.flexible())], spacing: PB.Space.s2) {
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
                    .padding(PB.Space.s4)
                    .background(cardBackground)

                    VStack(alignment: .leading, spacing: PB.Space.s2) {
                        Text("Route")
                            .font(PBType.title2)
                            .foregroundColor(PB.Text.primary)

                        LazyVGrid(columns: [.init(.flexible()), .init(.flexible()), .init(.flexible())], spacing: PB.Space.s2) {
                            ForEach(routeOptions, id: \.self) { option in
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
                    .padding(PB.Space.s4)
                    .background(cardBackground)

                    VStack(alignment: .leading, spacing: PB.Space.s2) {
                        Text("Reminder")
                            .font(PBType.title2)
                            .foregroundColor(PB.Text.primary)

                        DatePicker(
                            "Time",
                            selection: $reminderTime,
                            displayedComponents: .hourAndMinute
                        )
                        .datePickerStyle(.compact)
                        .labelsHidden()
                        .tint(PB.Accent.a300)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(PB.Space.s4)
                    .background(cardBackground)

                    Button {
                        confirmedSafety.toggle()
                    } label: {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: confirmedSafety ? "checkmark.square.fill" : "square")
                                .font(.system(size: 20, weight: .heavy))
                                .foregroundColor(confirmedSafety ? PB.Semantic.ok : PB.Text.tertiary)
                            Text("I understand this is a tracker log for a routine I already follow, not medical guidance from the app.")
                                .font(PBType.bodySmall)
                                .foregroundColor(PB.Text.primary)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer()
                        }
                        .padding(PB.Space.s4)
                        .background(cardBackground)
                    }
                    .buttonStyle(.plain)

                    Button {
                        let active = ActivePeptide(
                            peptideID: peptide.id.uuidString,
                            peptideName: peptide.name,
                            dosage: doseInput.formattedDose,
                            frequency: frequency,
                            route: route,
                            startDate: .now,
                            reminderHour: Calendar.current.component(.hour, from: reminderTime),
                            reminderMinute: Calendar.current.component(.minute, from: reminderTime)
                        )
                        active.supplyUnit = doseInput.unit
                        onSave(active)
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Save to Tracker")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBSolidButtonStyle(tone: .accent))
                    .disabled(!canSave)
                    .opacity(canSave ? 1 : 0.55)
                }
                .padding(PB.Space.s4)
            }
            .background(PB.Surface.bg1)
            .navigationTitle("Add Peptide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(PB.Text.secondary)
                }
            }
            .onAppear {
                if route.isEmpty {
                    route = routeOptions.first ?? "Route not specified"
                }
            }
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: PB.Radius.lg)
            .fill(PB.Surface.bg3)
            .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
    }

    private var canSave: Bool {
        doseInput.isReadyToSave && confirmedSafety && peptide.isTrackableInPersonalLog
    }
}

private struct StackChoiceButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(PBType.sans(13, weight: .semibold))
                .foregroundColor(isSelected ? PB.Surface.bg0 : PB.Text.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .fill(isSelected ? PB.Accent.a500 : PB.Surface.bg4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: PB.Radius.md)
                        .stroke(isSelected ? PB.Accent.a500 : PB.Hairline.regular, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Toast

struct AddedToStackToast: View {
    var body: some View {
        HStack(spacing: PB.Space.s2) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(PB.Section.journeyEmerald)
            Text("Added to Tracker")
                .font(PBType.label)
                .foregroundStyle(PB.Text.primary)
        }
        .padding(.horizontal, PB.Space.s4)
        .padding(.vertical, PB.Space.s2 + 2)
        .background(PB.Section.cardDark)
        .clipShape(Capsule())
        .overlay(
            Capsule().stroke(PB.Section.journeyEmerald.opacity(0.5), lineWidth: 1.5)
        )
        .pbShadow(.emeraldGlow)
    }
}
