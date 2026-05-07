import SwiftUI

// MARK: - PB Design System Tokens
// Source: design-handoff/peptide-bible-redesign/project/components/pb-tokens.css
//
// The CSS source uses OKLCH; values here are sRGB approximations matched by
// eye to the browser render. Refine in place by comparing simulator to the
// design artifacts if drift appears.

enum PB {

    // MARK: Surfaces (near-black, stepped by 1.5-2% lightness)

    enum Surface {
        static let bg0 = Color(hex: 0x08090C)   // app root
        static let bg1 = Color(hex: 0x0C0E13)   // screen bg
        static let bg2 = Color(hex: 0x11141B)   // section / raised
        static let bg3 = Color(hex: 0x171B24)   // card default
        static let bg4 = Color(hex: 0x1D222D)   // card elevated
        static let bg5 = Color(hex: 0x232836)   // input / pressed
    }

    // MARK: Hairlines (subtle white overlays used as borders)

    enum Hairline {
        static let regular = Color.white.opacity(0.06)
        static let strong  = Color.white.opacity(0.09)
        static let stronger = Color.white.opacity(0.14)
    }

    // MARK: Text

    enum Text {
        static let primary   = Color(hex: 0xEAF0F6) // t-1
        static let secondary = Color(hex: 0xC7D3E2) // t-2 — readable body/subtitle
        static let tertiary  = Color(hex: 0x95A6B8) // t-3 — mono labels / secondary affordances
        static let quaternary = Color(hex: 0x697789) // t-4 — disabled / metadata
    }

    // MARK: Accent (teal/blue — hue 230)
    // OKLCH lightness ramp at chroma 0.11-0.14, hue 230

    enum Accent {
        static let a50  = Color(hex: 0xF2F4F7)
        static let a100 = Color(hex: 0xD5DFE9)
        static let a200 = Color(hex: 0xB9CEE2)
        static let a300 = Color(hex: 0x96B8D7) // link / eyebrow tint
        static let a400 = Color(hex: 0x7DA6CD)
        static let a500 = Color(hex: 0x6497C1) // primary CTA fill / focus
        static let a600 = Color(hex: 0x4F83AF) // pressed
        static let a700 = Color(hex: 0x406A8E)
        static let a900 = Color(hex: 0x28415A) // subtle bg tint

        static let bg  = a500.opacity(0.14)  // faint accent wash
        static let bg2 = a500.opacity(0.22)  // focus ring / pill
    }

    // MARK: Gold (premium mark — hue 90, used sparingly)

    enum Gold {
        static let g300 = Color(hex: 0xDFCC9D)
        static let g500 = Color(hex: 0xC7B078) // premium accent / lock
        static let g700 = Color(hex: 0x8A7847)

        static let bg = g500.opacity(0.12)
    }

    // MARK: Semantic

    enum Semantic {
        static let ok    = Color(hex: 0x5FBD8D)
        static let warn  = Color(hex: 0xD9B25F)
        static let err   = Color(hex: 0xD76950)

        static let okBg   = ok.opacity(0.14)
        static let warnBg = warn.opacity(0.14)
        static let errBg  = err.opacity(0.14)
    }

    // MARK: Corner radii — continuous style

    enum Radius {
        static let xs: CGFloat = 6    // chips / pills-short
        static let sm: CGFloat = 10   // rows / inputs
        static let md: CGFloat = 14   // buttons
        static let lg: CGFloat = 18   // cards (default)
        static let xl: CGFloat = 24   // hero / sheets
        static let pill: CGFloat = 999
    }

    // MARK: Spacing — 4pt base

    enum Space {
        static let s1: CGFloat = 4    // inline gap
        static let s2: CGFloat = 8    // chip padding
        static let s3: CGFloat = 12   // row internal
        static let s4: CGFloat = 16   // card padding
        static let s5: CGFloat = 20   // screen gutter
        static let s6: CGFloat = 24   // block gap
        static let s7: CGFloat = 32   // section gap
        static let s8: CGFloat = 40   // hero padding
        static let s9: CGFloat = 48   // premium hero gap
    }

    // MARK: Safe area — bottom inset rule
    // CTAs must never sit flush with the home indicator.

    enum SafeArea {
        static let ctaBottomInset: CGFloat = 28
    }
}

// Note: `Color(hex:)` helper lives in Utilities/Theme.swift (legacy) so it's
// already available app-wide. When the legacy Theme.swift is finally removed,
// reintroduce the extension here.
