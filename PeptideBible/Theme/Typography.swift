import SwiftUI
import UIKit

// MARK: - PB Typography
// Use reliable system fonts until custom font files are bundled. This avoids
// noisy runtime font-descriptor warnings while keeping the larger release scale.

enum PBType {

    // MARK: Families

    static func sans(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo textStyle: Font.TextStyle = .body) -> Font {
        scaled(size, uiWeight(weight), .rounded, uiTextStyle(textStyle))
    }

    static func mono(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo textStyle: Font.TextStyle = .caption) -> Font {
        scaled(size, uiWeight(weight), .monospaced, uiTextStyle(textStyle))
            .monospacedDigit()
    }

    private static func scaled(
        _ size: CGFloat,
        _ weight: UIFont.Weight,
        _ design: UIFontDescriptor.SystemDesign,
        _ textStyle: UIFont.TextStyle
    ) -> Font {
        let base = UIFont.systemFont(ofSize: size, weight: weight)
        let descriptor = base.fontDescriptor.withDesign(design) ?? base.fontDescriptor
        let scaled = UIFontMetrics(forTextStyle: textStyle).scaledFont(for: UIFont(descriptor: descriptor, size: size))
        return Font(scaled)
    }

    private static func uiWeight(_ weight: Font.Weight) -> UIFont.Weight {
        switch weight {
        case .ultraLight: return .ultraLight
        case .thin: return .thin
        case .light: return .light
        case .regular: return .regular
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        default: return .regular
        }
    }

    private static func uiTextStyle(_ textStyle: Font.TextStyle) -> UIFont.TextStyle {
        switch textStyle {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .body: return .body
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        @unknown default: return .body
        }
    }

    // MARK: Sans scale

    static let display   = sans(38, weight: .semibold, relativeTo: .largeTitle)   // hero titles
    static let title1    = sans(30, weight: .semibold, relativeTo: .title)
    static let title2    = sans(24, weight: .semibold, relativeTo: .title2)
    static let title3    = sans(19, weight: .semibold, relativeTo: .title3)
    static let body      = sans(17, weight: .regular, relativeTo: .body)
    static let bodySmall = sans(15, weight: .regular, relativeTo: .subheadline)
    static let label     = sans(15, weight: .medium, relativeTo: .callout)

    // MARK: Mono scale — tabular numerics, eyebrows, micro labels

    static let eyebrow = mono(11, weight: .medium, relativeTo: .caption)      // UPPERCASE .18em tracking
    static let micro   = mono(11, weight: .medium, relativeTo: .caption2)
    static let number  = mono(26, weight: .semibold, relativeTo: .title2)    // stat numeric
    static let numberSmall = mono(17, weight: .medium, relativeTo: .body)  // inline tabular
    static let numberLarge = mono(46, weight: .semibold, relativeTo: .largeTitle) // hero stat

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
