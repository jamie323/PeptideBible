# PeptideBible App Store Submission Kit

Last updated: June 12, 2026

## Recommended App Store Connect Metadata

### App name
`Peptide Bible`

### Subtitle
`Research, Rank & Track`

### Promotional text
`Search the PeptideDex, compare evidence, track your own routines, and unlock Frontier Radar with Peptide Pass.`

### Description
Peptide Bible is an educational peptide intelligence reference designed to help users search peptide cards, understand what a peptide does, compare evidence strength, follow frontier research signals, and keep a personal log for routines they already follow.

Features:
- Search the PeptideDex by name, alias, goal, evidence, popularity, and frontier status
- Open peptide profiles with plain-English use cases, evidence context, safety labels, and source trails
- Browse goal-ranked PeptideDex results without leaving the main discovery screen
- Explore Frontier Radar briefs for emerging research signals and credibility context
- Keep personal log entries and reminders for user-entered routines
- Unlock premium profiles, source packets, Frontier Radar details, and advanced filters with Peptide Pass

Important:
- This app is intended for educational and personal tracking purposes only
- It does not provide medical advice or replace guidance from a licensed clinician

Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/

### Keywords
`peptides,peptide guide,peptidex,health journal,wellness log,research watchlist,glp1,stack log`

### Categories
- Primary: `Health & Fitness`
- Secondary: `Reference`

### Age rating recommendation
Use a conservative rating and review the questionnaire carefully. Because the app discusses compounds, dosing context, and health-related routines, a higher age rating may be appropriate depending on your final questionnaire answers.

## Screenshot Plan

Use real device screenshots only. Keep text overlays factual and tied to shipped features.

1. PeptideDex
   Caption: `Every peptide. One dex.`
   File: `docs/app-store/screenshots/iphone-17-pro-max/peptidex.png`
2. Collector cards
   Caption: `Cards built like trading cards.`
   File: `docs/app-store/screenshots/iphone-17-pro-max/detail.png`
3. Secret Lab / Peptide Pass
   Caption: `Unlock the Secret Lab.`
   File: `docs/app-store/screenshots/iphone-17-pro-max/secretLab.png`
4. Evidence / source proof
   Caption: `Read the data. Skip the broscience.`
   File: `docs/app-store/screenshots/iphone-17-pro-max/evidence.png`
5. Goal mode in PeptideDex
   Caption: `Pick a goal. Compare matches.`
   File: `docs/app-store/screenshots/iphone-17-pro-max/goal-mode.png`
6. Stack / Personal Log
   Caption: `Track your routine clearly.`
   File: `docs/app-store/screenshots/iphone-17-pro-max/stack.png`
7. Optional Settings
   Caption: `Restore, manage, and review safety links`
   File: capture only if you want a subscription-management/legal screenshot in the listing.

### Screenshot status

The previous Home/Bible/Discover screenshots were moved to:

`docs/app-store/screenshots/iphone-17-pro-max-stale-pre-peptidex/`

They are not current launch assets. The current App Store-ready set now exists in `docs/app-store/screenshots/iphone-17-pro-max/` and includes PeptideDex, collector cards, Secret Lab / Peptide Pass, evidence context, goal mode, and Stack. `contact-sheet.png` is for visual QA only.

## App Privacy Details

### Current release recommendation
- Tracking: `No`
- Data collected: `Yes`
- Data type to disclose: `Purchases > Purchase History`
- Purpose: `App Functionality` for entitlement validation, restore purchases, and subscription management. If you use RevenueCat charts/reporting for subscription performance, also review whether `Analytics` applies in App Store Connect.
- Linked to user: review against RevenueCat's current App Privacy guidance and your configured app-user-ID behavior before final submission.

### Why
The current build stores onboarding, personal log, reminder, and metric data locally on device using SwiftData and `UserDefaults`. It requests notification permission for local reminders. Purchases are processed by Apple/StoreKit and RevenueCat for entitlement validation, restore, and subscription management. The app does not use third-party advertising or tracking SDKs.

### Important submission note
If you add any of the following before release, you must update App Privacy answers before submission:
- Real Supabase sync or cloud backup
- Account creation or sign-in
- Analytics, crash reporting, or ad SDKs
- Photo uploads
- Any backend that stores user-entered health or tracking data

## Review Notes Draft

Paste a version of this into App Review Notes:

`Peptide Bible is an educational PeptideDex reference, Frontier Radar archive, and personal logging app. No account is required. User-entered routine and metric data is stored locally on device in the current version. Purchases are processed through Apple/StoreKit and RevenueCat for Peptide Pass entitlement validation, restore, and subscription management. The app uses local notifications for reminders and does not use HealthKit, camera, photo uploads, third-party advertising, or tracking SDKs in this release. The app does not calculate dosages, recommend protocols, sell/source peptides, or provide diagnosis or treatment. Users manually enter tracker plans. Dose text is educational label/source context only for approved or source-backed references. The app uses Apple’s standard Terms of Use (EULA): https://www.apple.com/legal/internet-services/itunes/dev/stdeula/. The paywall includes functional Terms and Privacy links and presents billed subscription amount/frequency as the primary pricing element.`

A copy-paste version is also saved at `docs/app-store/review-notes.txt`.

### Subscription product IDs
- `com.vulcanforged.peptidebible.monthly`
- `com.vulcanforged.peptidebible.yearly`

## Required Public URLs

Use these public HTTPS URLs in App Store Connect:
- Privacy Policy URL: [https://peptidebible-support.vercel.app/privacy](https://peptidebible-support.vercel.app/privacy)
- Support URL: [https://peptidebible-support.vercel.app/support](https://peptidebible-support.vercel.app/support)
- Terms of Use (EULA): [https://www.apple.com/legal/internet-services/itunes/dev/stdeula/](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)

## Final Pre-Submission Checklist

- Host the privacy policy and support pages on a public HTTPS URL
- Add or confirm the support contact on the support page
- Include the standard Apple EULA link in the App Store description or EULA metadata field
- Paste the metadata above into App Store Connect
- Upload screenshots captured from the shipped UI
- Enter App Privacy with Purchase History disclosed for RevenueCat/StoreKit purchase processing unless your final RevenueCat/App Store privacy review says otherwise
- Add the review notes draft and subscription product IDs
- Double-check all copy for educational framing and avoid medical promises
