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

    // MARK: Legacy section accents, now namespaced under PB

    enum Section {
        static let deepSpaceNavy = Color(hex: 0x0A1929)
        static let midnightPurple = Color(hex: 0x1A0F3D)
        static let electricBlue = Color(hex: 0x00B4D8)
        static let neonCyan = Color(hex: 0x90E0EF)
        static let bibleViolet = Color(hex: 0x9B5DE5)
        static let bibleMagenta = Color(hex: 0xF15BB5)
        static let journeyEmerald = Color(hex: 0x00C896)
        static let journeyLime = Color(hex: 0xA1E887)
        static let goalOrange = Color(hex: 0xFF6B35)
        static let goalCoral = Color(hex: 0xFF9F1C)
        static let homeAzure = Color(hex: 0x3A86FF)
        static let homeTeal = Color(hex: 0x06D6A0)
        static let cardDark = Color(hex: 0x0F2744)
        static let cardDarkElevated = Color(hex: 0x142F50)
        static let cardVioletTint = Color(hex: 0x1F1140)
        static let cardEmeraldTint = Color(hex: 0x0A2A24)
        static let cardOrangeTint = Color(hex: 0x2E1710)
    }

    // MARK: Gradients

    enum Gradient {
        static let header = LinearGradient(
            colors: [Section.deepSpaceNavy, Section.electricBlue.opacity(0.8)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let hero = LinearGradient(
            colors: [Section.midnightPurple, Section.bibleViolet, Section.electricBlue],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let premium = LinearGradient(
            colors: [Gold.g500, Gold.g300, Gold.g500.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let premiumDeep = LinearGradient(
            colors: [Gold.g700, Gold.g500, Gold.g300],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let card = LinearGradient(
            colors: [Section.cardDark, Section.cardDarkElevated],
            startPoint: .top,
            endPoint: .bottom
        )

        static let evidence = LinearGradient(
            colors: [Section.electricBlue, Section.neonCyan],
            startPoint: .leading,
            endPoint: .trailing
        )

        static let bible = LinearGradient(
            colors: [Section.bibleViolet, Section.bibleMagenta],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let journey = LinearGradient(
            colors: [Section.journeyEmerald, Section.journeyLime],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let goal = LinearGradient(
            colors: [Section.goalOrange, Section.goalCoral],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let home = LinearGradient(
            colors: [Section.deepSpaceNavy, Color(hex: 0x174564), Section.homeTeal.opacity(0.92)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let secretLab = LinearGradient(
            colors: [Section.midnightPurple, Section.deepSpaceNavy, Gold.g700.opacity(0.3)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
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

    // MARK: Tracker-specific accents
    // Kept inside the shared token namespace so the tracker does not drift into
    // a separate visual system while we continue consolidating older tokens.

    enum Tracker {
        static let navyTop = Color(hex: 0x071B31)
        static let navyBottom = Color(hex: 0x0B1323)
        static let cardBlue = Color(hex: 0x123A66)
        static let cardBlue2 = Color(hex: 0x0E2A4C)
        static let electricBlue = Color(hex: 0x2F83FF)
        static let softBlue = Color(hex: 0xDDEEFF)
        static let green = Color(hex: 0x36B957)
        static let mint = Color(hex: 0xDFF8E4)
        static let lime = Color(hex: 0xA7E777)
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
        static let xxs: CGFloat = 8
        static let sm: CGFloat = 10   // rows / inputs
        static let compact: CGFloat = 12
        static let md: CGFloat = 14   // buttons
        static let button: CGFloat = 16
        static let lg: CGFloat = 18   // cards (default)
        static let modal: CGFloat = 22
        static let xl: CGFloat = 24   // hero / sheets
        static let sheet: CGFloat = 28
        static let xxl: CGFloat = 32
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
