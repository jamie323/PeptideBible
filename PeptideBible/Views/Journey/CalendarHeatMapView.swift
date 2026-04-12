import SwiftUI

struct CalendarHeatMapView: View {
    let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        VStack(alignment: .leading, spacing: PBSpacing.md) {
            Text("Adherence")
                .font(PBFont.labelLarge)
                .foregroundStyle(PBColors.textPrimary)

            // Day labels
            HStack(spacing: 0) {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { day in
                    Text(day)
                        .font(PBFont.labelMicro)
                        .foregroundStyle(PBColors.textMuted)
                        .frame(maxWidth: .infinity)
                }
            }

            // Calendar grid
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(0..<35) { day in
                    let adherence = sampleAdherence(for: day)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(adherenceColor(adherence))
                        .frame(height: 28)
                        .overlay {
                            if day < 12 {
                                Text("\(day + 1)")
                                    .font(.system(size: 10))
                                    .foregroundStyle(PBColors.textMuted)
                            }
                        }
                }
            }

            // Legend
            HStack(spacing: PBSpacing.md) {
                HStack(spacing: 4) {
                    Circle().fill(PBColors.bioGreen).frame(width: 8, height: 8)
                    Text("All taken").font(PBFont.labelMicro).foregroundStyle(PBColors.textMuted)
                }
                HStack(spacing: 4) {
                    Circle().fill(PBColors.warningAmber).frame(width: 8, height: 8)
                    Text("Partial").font(PBFont.labelMicro).foregroundStyle(PBColors.textMuted)
                }
                HStack(spacing: 4) {
                    Circle().fill(PBColors.errorRed.opacity(0.5)).frame(width: 8, height: 8)
                    Text("Missed").font(PBFont.labelMicro).foregroundStyle(PBColors.textMuted)
                }
            }
        }
        .pbCard()
    }

    private func sampleAdherence(for day: Int) -> Double {
        if day >= 12 { return -1 } // Future
        let sample = [1.0, 1.0, 0.5, 1.0, 0.0, 1.0, 1.0, 1.0, 0.5, 1.0, 1.0, 1.0]
        return sample[day]
    }

    private func adherenceColor(_ value: Double) -> Color {
        if value < 0 { return PBColors.cardDarkElevated.opacity(0.3) }
        if value >= 1.0 { return PBColors.bioGreen }
        if value > 0 { return PBColors.warningAmber }
        return PBColors.errorRed.opacity(0.5)
    }
}

#Preview {
    CalendarHeatMapView()
        .padding()
        .background(PBColors.deepSpaceNavy)
        .preferredColorScheme(.dark)
}
