# PeptideBible App Store Submission Kit

Last updated: April 19, 2026

## Recommended App Store Connect Metadata

### App name
`The Peptide Bible`

### Subtitle
`Peptide guide & tracker`

### Promotional text
`Explore a curated peptide reference, log your routine, follow emerging research watchlists, and unlock the full library with Bible Pass.`

### Description
The Peptide Bible is an educational peptide reference and tracking app designed to help users explore compounds, organize their stack, and monitor personal routines in one place.

Features:
- Browse a curated peptide library with category, trend, and evidence context
- Search peptides by goal and discover related compounds
- Track doses, reminders, injection sites, and personal metrics
- Follow emerging research watchlists in Secret Lab
- Unlock premium content and advanced tracking with Bible Pass

Important:
- This app is intended for educational and personal tracking purposes only
- It does not provide medical advice or replace guidance from a licensed clinician

### Keywords
`peptides,peptide guide,dose tracker,health journal,wellness log,research watchlist,glp1,stack log`

### Categories
- Primary: `Health & Fitness`
- Secondary: `Reference`

### Age rating recommendation
Use a conservative rating and review the questionnaire carefully. Because the app discusses compounds, dosing context, and health-related routines, a higher age rating may be appropriate depending on your final questionnaire answers.

## Screenshot Plan

Use real device screenshots only. Keep text overlays factual and tied to shipped features.

1. Home
   Caption: `Explore a curated peptide library`
   File: `docs/app-store/screenshots/iphone-17-pro-max/home.png`
2. Encyclopedia
   Caption: `Browse peptides by trend and category`
   File: `docs/app-store/screenshots/iphone-17-pro-max/encyclopedia.png`
3. Encyclopedia detail
   Caption: `See evidence, history, and research context`
   File: `docs/app-store/screenshots/iphone-17-pro-max/detail.png`
3. Goal search
   Caption: `Find peptides by your goals`
   File: `docs/app-store/screenshots/iphone-17-pro-max/goalSearch.png`
4. Journey
   Caption: `Track doses, reminders, and progress`
   File: `docs/app-store/screenshots/iphone-17-pro-max/journey.png`
6. Secret Lab
   Caption: `Follow emerging research watchlists`
   File: `docs/app-store/screenshots/iphone-17-pro-max/secretLab.png`
7. Paywall
   Caption: `Unlock the full library with Bible Pass`
   File: `docs/app-store/screenshots/iphone-17-pro-max/paywall.png`

### Captured screenshot set

A 7-screen iPhone 17 Pro Max set has already been captured from the current build at:

`docs/app-store/screenshots/iphone-17-pro-max/`

Each PNG is `1320 x 2868` and ready for review or upload.

## App Privacy Details

### Current release recommendation
- Tracking: `No`
- Data collected: `No`

### Why
The current build stores profile, stack, dose log, and metric data on device using SwiftData and `UserDefaults`. It requests notification permission for local reminders, and uses StoreKit for subscriptions. The current codebase does not send readable user data to your own servers or third-party analytics services.

### Important submission note
If you add any of the following before release, you must update App Privacy answers before submission:
- Real Supabase sync or cloud backup
- Account creation or sign-in
- Analytics, crash reporting, or ad SDKs
- Photo uploads
- Any backend that stores user-entered health or tracking data

## Review Notes Draft

Paste a version of this into App Review Notes:

`The Peptide Bible is an educational reference and personal tracking app. No account is required. User-entered routine and metric data is stored locally on device in the current version. The app uses StoreKit subscriptions for Bible Pass and local notifications for reminders. The app does not use HealthKit, camera, photo uploads, or third-party analytics in this release.`

A copy-paste version is also saved at `docs/app-store/review-notes.txt`.

### Subscription product IDs
- `com.vulcanforged.peptidebible.monthly`
- `com.vulcanforged.peptidebible.yearly`

## Required Public URLs

Use these public HTTPS URLs in App Store Connect:
- Privacy Policy URL: [https://peptidebible-support.vercel.app/privacy](https://peptidebible-support.vercel.app/privacy)
- Support URL: [https://peptidebible-support.vercel.app/support](https://peptidebible-support.vercel.app/support)

## Final Pre-Submission Checklist

- Host the privacy policy and support pages on a public HTTPS URL
- Add or confirm the support contact on the support page
- Paste the metadata above into App Store Connect
- Upload screenshots captured from the shipped UI
- Enter App Privacy as `Data Not Collected` only if the release still matches the current codebase
- Add the review notes draft and subscription product IDs
- Double-check all copy for educational framing and avoid medical promises
