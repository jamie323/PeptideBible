import SwiftUI

// MARK: - PB Typography
// Use reliable system fonts until custom font files are bundled. This avoids
// noisy runtime font-descriptor warnings while keeping the larger release scale.

enum PBType {

    // MARK: Families

    static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
            .monospacedDigit()
    }

    // MARK: Sans scale

    static let display   = sans(38, weight: .semibold)   // hero titles
    static let title1    = sans(30, weight: .semibold)
    static let title2    = sans(24, weight: .semibold)
    static let title3    = sans(19, weight: .semibold)
    static let body      = sans(17, weight: .regular)
    static let bodySmall = sans(15, weight: .regular)
    static let label     = sans(15, weight: .medium)

    // MARK: Mono scale — tabular numerics, eyebrows, micro labels

    static let eyebrow = mono(11, weight: .medium)      // UPPERCASE .18em tracking
    static let micro   = mono(11, weight: .medium)
    static let number  = mono(26, weight: .semibold)    // stat numeric
    static let numberSmall = mono(17, weight: .medium)  // inline tabular
    static let numberLarge = mono(46, weight: .semibold) // hero stat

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
