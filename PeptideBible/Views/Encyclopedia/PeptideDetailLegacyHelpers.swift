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

                VStack(alignment: .leading, spacing: PBSpacing.sm) {
                    HStack(spacing: PBSpacing.sm) {
                        Image(systemName: "crown.fill")
                            .foregroundStyle(PBColors.moltenGold)
                        Text("Inside Bible Pass")
                            .font(PBFont.labelLarge)
                            .foregroundStyle(PBColors.moltenGold)
                    }

                    LockedFeatureRow(icon: "text.book.closed.fill", text: "Full profile")
                    LockedFeatureRow(icon: "syringe.fill", text: "Source-backed dose context")
                    LockedFeatureRow(icon: "chart.bar.fill", text: "Evidence, stage, and sources")
                    LockedFeatureRow(icon: "rectangle.stack.fill", text: "Tracker tools")
                }
                .padding(PBSpacing.lg)
                .background(PBColors.cardDark)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.xl))
                .overlay(
                    RoundedRectangle(cornerRadius: PBRadius.xl)
                        .stroke(PBColors.moltenGold.opacity(0.4), lineWidth: 1.5)
                )
                .padding(.horizontal)

                VStack(alignment: .leading, spacing: PBSpacing.xs) {
                    Text("No fake certainty")
                        .font(PBFont.labelLarge)
                        .foregroundStyle(PBColors.textPrimary)

                    Text("Unsupported details stay locked until a source packet exists.")
                        .font(PBFont.bodySmall)
                        .foregroundStyle(PBColors.textSecondary)
                }
                .padding(PBSpacing.md)
                .background(PBColors.cardDarkElevated)
                .clipShape(RoundedRectangle(cornerRadius: PBRadius.lg))
                .padding(.horizontal)

                VStack(spacing: PBSpacing.sm) {
                    Button(action: onUnlock) {
                        HStack {
                            Image(systemName: "lock.open.fill")
                            Text("Unlock with Bible Pass")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(PBGoldButtonStyle())

                    Text("App Store pricing shown at checkout")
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
    @State private var doseAmount: String = ""
    @State private var doseUnit: String = StackEntryCatalog.doseUnits[0]
    @State private var frequency: String = "daily"
    @State private var route: String = "SubQ"
    @State private var reminderTime = Date()

    private var referenceDose: String {
        peptide.dosage?.typicalDose ?? ""
    }

    private var doseInput: StackDoseInput {
        StackDoseInput(amount: doseAmount, unit: doseUnit)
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

                        PBBadge(text: "Personal log", style: .blue)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(PB.Space.s4)
                    .background(cardBackground)

                    VStack(alignment: .leading, spacing: PB.Space.s2) {
                        Text("Dose").font(PBType.title2).foregroundColor(PB.Text.primary)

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
                            Text("Reference: \(referenceDose)")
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
                    .disabled(!doseInput.isReadyToSave)
                    .opacity(doseInput.isReadyToSave ? 1 : 0.55)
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
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: PB.Radius.lg)
            .fill(PB.Surface.bg3)
            .overlay(RoundedRectangle(cornerRadius: PB.Radius.lg).stroke(PB.Hairline.regular, lineWidth: 1))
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
