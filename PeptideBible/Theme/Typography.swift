import SwiftUI

// MARK: - PB Typography
// Sans body: Inter (not yet bundled — falls back to SF Pro).
// Mono: JetBrains Mono (not yet bundled — falls back to SF Mono).
// Both register via `.custom(..., fallback:)`, so the legacy system fonts
// take over until the TTF files are added to the bundle.

enum PBType {

    // MARK: Families

    private static let sans = "Inter"
    private static let mono = "JetBrains Mono"

    static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(sans, size: size, relativeTo: .body)
            .weight(weight)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .custom(mono, size: size, relativeTo: .caption)
            .weight(weight)
            .monospacedDigit()
    }

    // MARK: Sans scale

    static let display   = sans(32, weight: .semibold)   // hero titles
    static let title1    = sans(24, weight: .semibold)
    static let title2    = sans(20, weight: .semibold)
    static let title3    = sans(17, weight: .semibold)
    static let body      = sans(15, weight: .regular)
    static let bodySmall = sans(13, weight: .regular)
    static let label     = sans(13, weight: .medium)

    // MARK: Mono scale — tabular numerics, eyebrows, micro labels

    static let eyebrow = mono(10, weight: .medium)      // UPPERCASE .18em tracking
    static let micro   = mono(10, weight: .medium)
    static let number  = mono(22, weight: .semibold)    // stat numeric
    static let numberSmall = mono(15, weight: .medium)  // inline tabular
    static let numberLarge = mono(40, weight: .semibold) // hero stat

    // MARK: Dynamic Type strategy
    //
    // Body and above scale normally via `.dynamicTypeSize(...DynamicTypeSize.xxxLarge)`.
    // Mono labels (eyebrow/micro) are affordance, not content — cap at XL so they
    // don't overwhelm at accessibility sizes. Attach `.pbMonoDynamicType()` at the
    // site to apply.
}

// MARK: - Text style helpers

extension Text {
    /// Applies tracking + uppercase styling used for mono "eyebrow" labels
    /// (e.g. "PHASE 2 · SCREEN 03 · HOME V2").
    func pbEyebrow(color: Color = PB.Accent.a300) -> Text {
        self
            .font(PBType.eyebrow)
            .tracking(1.8)
            .foregroundColor(color)
    }

    /// Mono micro label (e.g. "PROTOCOL", "STREAK"). Dimmer than eyebrow.
    func pbMicro(color: Color = PB.Text.tertiary) -> Text {
        self
            .font(PBType.micro)
            .tracking(1.4)
            .foregroundColor(color)
    }
}

extension View {
    /// Caps Dynamic Type at XL for mono labels — they are affordance, not content.
    func pbMonoDynamicType() -> some View {
        self.dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}
