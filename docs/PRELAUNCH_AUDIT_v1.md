# Peptide Bible — Pre-Launch UX/UI/Monetization Audit

Audited live in iOS Simulator (iPhone 17 Pro Max, iOS 26.2, Debug build).
Walked: full onboarding (11 steps), Home, Bible, Discover, Goal Results,
Peptide Detail, Add-to-Stack sheet, Secret Lab (top + scroll), Track / Journey,
Settings sheet. Cross-referenced every screen against source.

The app feels close to ship — design language is strong, the "Peptidex"
metaphor is differentiated, and the dark theme with gold/blue accents reads
premium. But there is a tier of P0 issues that will hurt rating, conversion,
or App Store review if shipped as-is. They're cheap to fix.

---

## P0 — Ship-blockers (fix before TestFlight build for review)

### 1. ReviewService is wired but never called → no rating prompts will ever fire
`Services/ReviewService.swift` defines a clean policy (5 deep dives / 10 doses
logged / 14-day streak, capped at 1/90 days, max 3/year). But `grep -r
ReviewService` shows it is referenced *only inside its own file*. Nothing in
`PeptideDetailView`, `DoseLogView`, `JourneyHomeView`, or any view-model calls
`ReviewService.shared.trackPeptideViewed()` etc.

This is a silent monetization-of-attention leak: the app will accumulate
zero organic 5-star reviews, which murders ranking. Wire it in:

- `PeptideDetailView.onAppear` → `ReviewService.shared.trackPeptideViewed()`
- `JourneyViewModel.logDose(...)` (after successful log) → `trackDoseLogged()`
- Streak update path in `JourneyViewModel` → `trackStreakUpdate(streak)`

Also add one explicit in-app share/rate row in Settings (see #3).

### 2. Settings is missing legally-required and conversion-critical rows
`HomeView.swift` → `SettingsView` currently contains only:
- Access status card ("Free Mode" / "Peptide Pass Active")
- Tester Premium toggle (DEBUG only)

Missing — Apple will likely reject for the first three:
- **Restore Purchases** (Apple Guideline 3.1.1; required for any auto-renew sub)
- **Manage Subscription** deep link → `https://apps.apple.com/account/subscriptions`
- **Terms of Use** + **Privacy Policy** (in-app, not just on paywall)
- **Rate Peptide Bible** (`SKStoreReviewController.requestReview`)
- **Share Peptide Bible** (UIActivityViewController with App Store URL)
- **Contact Support** (mailto:)
- **Notification preferences** (toggle the same 5 categories from onboarding)
- **Reminder time / Calendar units** (the tracker has these but no surface)
- **Reset Onboarding** (helpful internally; can hide behind 7-tap easter egg)
- **Version / Build** footer

### 3. NotificationPermissionView shows the wrong title
`Views/Onboarding/NotificationPermissionView.swift:34` —
title is `"Want access to top-secret peptide research?"`, a copy-paste from
`SecretLabTeaser`. Replace with something like
`"Stay first to know."` or `"Pick what we ping you about."`.

This is the most visible copy bug in the flow — it's the screen that sits
between the user and the iOS notification system prompt.

### 4. Hard-coded "203" contradicts the live catalog count of 283
Three places hard-code `203`:
- `PaywallView.swift:163` → "PRO DEX — 203 entries"
- `PaywallView.swift:122` (hero strapline alignment OK)
- `HomeView.swift:197` → `PrimaryActionCard(subtitle: "203-card lookup")`
- `PaywallView.swift:28` → `freeIncludes` says "3 starter peptides"

The live encyclopedia returns **283** cards (visible in the Bible tab header)
and `lockedCount` is computed dynamically in `HomeView.unlockBanner`. Either:

- a. Remove the hardcoded `203`s and bind to `listVM.peptides.count`, or
- b. Pick one canonical number per surface (curated profiles vs total
  searchable entries) and keep the gap clearly labelled.

Per `FINAL_POLISH_AUDIT.md` you already flagged this risk — the fix didn't
land. App Store reviewers will spot the inconsistency.

### 5. Sticky-header overlap with the Dynamic Island
On Secret Lab (after scrolling past hero) and on Peptide Detail, the
"New / Emerging" / "Quick Read" / "Evidence" labels render *behind*
the Dynamic Island cutout because `stickyHeader` uses
`.ignoresSafeArea(edges: .top)` without re-padding the inner content for the
status-bar height.

Patch: in `PeptideListView.swift:51-57` and `SecretLabView` headers, wrap the
inner VStack in `.padding(.top, geometry.safeAreaInsets.top)` (or use
`safeAreaInset(edge: .top)` instead of `ignoresSafeArea`).

Screenshot evidence: `/tmp/pb_eval/19_lab_scroll2.png`,
`/tmp/pb_eval/27_detail2.png`.

### 6. Onboarding only collects 4 goals — Discover offers 10
- Onboarding (`GoalsSelectionView`): Weight Loss, Recovery, Cognitive,
  Longevity.
- Discover (`GoalSearchView`): Anti-Aging (19), Weight Loss (131),
  Muscle Growth (21), Cognitive (110), Recovery (31), Sleep (4),
  Skin & Hair (10), Longevity (104), Mood (18), Sexual Health (15).

A user who actually came for "skin" or "muscle" tells the app nothing about
that intent during onboarding, and the personalised "starter library" on the
Get Started screen is generic. Either expand onboarding to all 10 (in a 2×5
grid) or remove the goal step from onboarding entirely and rely on Discover.
The current state is the worst of both worlds.

### 7. Paywall presents only annual & monthly, no trial, no lifetime
`SubscriptionService.swift` only knows `monthly` and `yearly`. No
introductory free-trial period configured. For a category with
high-discretionary spend (peptides cost 100–400 USD/mo), a 3-day or 7-day
free trial moves yearly take-up by ~2× in our other apps (FreeFall data
should generalise here). Configure intro offer in App Store Connect on the
yearly product, then surface "**Try free for 7 days**" as the primary CTA
when `product.subscription.introductoryOffer` is non-nil.

Also: the lifetime/one-time SKU is intentionally omitted per the source
comment. For peptide research (not a daily-stickiness app), a $79 lifetime
absolutely should ship. Many users will never re-subscribe to a reference
app and the LTV is bigger if they pay once at install.

---

## P1 — High-impact polish (ship in v1.0 if at all possible)

### 8. Onboarding is 11 steps long
Welcome → Knowledge → Goals → Current usage → Evidence preview → Deep dive
preview → Journey preview → Retatrutide teaser → Secret Lab teaser →
Notifications → Get Started. That's three explanatory "preview" screens in
the middle which add zero personalisation and are pure marketing.

Recommended cut: kill steps 5, 6, 7 (Evidence/Deep dive/Journey previews).
Move the "you can track / see evidence" idea into a single 3-bullet card on
Get Started. Length goes from 11 → 7 steps. Expect ~10–15% lift in
completion vs the current 11-step funnel.

### 9. Secret Lab paywall is decorative
`SecretLabView.premiumCTA` is a banner that opens Paywall, but the actual
content above (verified/speculative briefs, attention/credibility scores,
Source links) is fully readable for free users. There is no blur, no
locked-card state, no preview-then-fade. The Lab is your premium hook —
this is the surface where free users should *feel* the wall, not just see
a button suggesting one.

Pattern: show 2 articles in full → blur the rest with a `mask(LinearGradient)`
fade → "Unlock the rest of the radar →" CTA fixed on top of the fade. Keep
the visual radar/sweep on top so the page still looks alive.

### 10. Filter bug on Secret Lab
`SecretLabView.body` renders two grids:
- `radarGrid(title: filter.title, peptides: Array(filteredPeptides.prefix(4)))`
- `radarGrid(title: "Highest Evidence", peptides: Array(highestEvidence.prefix(4)))`

When the user picks the "Highest evidence" filter chip, both grids show the
same 4 peptides under different headings. Either filter-aware the second
grid, or hardcode the first to "Trending" (a fixed third sort) instead of
letting it follow the chip.

### 11. Onboarding step 7 — Retatrutide card has contradictory phase labels
`RetatrutideTeaser.swift` (rendered as step 7) shows the corner badge
`PHASE 3` while inside the card a "24% Phase 2" stat is displayed. Pick one.
For a research-credibility brand, mismatched phase labels read amateur.

### 12. Onboarding "starter library" doesn't reflect choices
`GetStartedView.swift` shows BPC-157, GHK-Cu, Semaglutide as the starter set
regardless of what the user picked in steps 2/3/4. If you committed to a
personalised onboarding flow, this is the screen where it must pay off.
Either:
- Filter `PeptideCatalog` by the user's goals + current usage and show 3
  matched peptides ("Recovery & Healing — for you"), or
- Drop the "starter library is ready" framing and use the screen as a
  generic 3-card preview ("Top 3 most-searched this week").

### 13. Welcome (step 1) shows a back chevron
`WelcomeView` calls `PBOnboardingChrome(step: 1, ...)`. The chevron is
greyed but still rendered, occupying tap space. On step 1 it should be
absent (`Color.clear.frame(width: 34)` in its place) so the screen feels
like a true start, not a continuation.

### 14. Bible tab "0 cards" flicker on first load
First launch into the Bible tab showed `Peptidex 0 cards · 0 shown · 0 more
· Peptide Pass` for ~600ms before populating. Add a skeleton loading state
(or at minimum hide the unlock footer + "shown" line until
`vm.peptides.isEmpty == false`).

### 15. Bottom tab bar custom hit-test is fragile
During testing, several taps near the lab/discover icons missed and the
tap fell through to the underlying scroll content (visible "P-14 (Bremen-
lactide)" text peeks under the tab bar). Verify the floating tab bar's
`.contentShape(Rectangle())` covers the full visible pill, not just the
icon glyph.

### 16. Add-to-Stack modal lacks dosage guardrails
The Add Peptide sheet (from Detail page) accepts "Dose" as free text
("e.g. 250 mcg") with no unit picker, no validation, no peptide-specific
default. For a research/tracking app this is fine, but the placeholder
"e.g. 250 mcg" appears even on Semaglutide where typical dosing is 0.25 mg.
Either pre-fill the placeholder per peptide from `Peptide.defaultDosing`,
or add a unit segmented control (mcg / mg / IU).

### 17. Discover has no "browse all" path
Discover requires picking a goal first. Users who don't yet know what
they're looking for hit a wall. Add an inert-looking "Browse the full
library →" row above the goal grid (routes to the Bible tab).

---

## P2 — Polish & monetization upside (post-launch quick wins)

### 18. Paywall has unrendered marketing assets
`PaywallView.swift` defines but never inserts:
- `freeIncludesStrip` (dashed border "Free plan includes…")
- `testimonial` (5-star research workflow quote)
- `proofTile` helper

Either delete them, or insert the testimonial above the plan selector — a
single quote lifts conversion measurably. The current hero is just price +
copy with no social proof.

### 19. No "save 52%" anchor on Annual plan
Yearly = $39.99, Monthly = $6.99 → annual saves the user 52%. Show that
explicitly: under the Annual row badge `BEST VALUE`, add `Save 52% vs
monthly` in green mono. Also display the per-month equivalent:
`$3.33/mo billed annually`. Both significantly increase yearly mix in
similar apps.

### 20. No "introductory offer" plumbing in Paywall CTA copy
`ctaTitle` flips between "Subscribe" / "Subscribing…" / "Restore". When you
add the 7-day trial, the CTA must read **"Start 7-Day Free Trial"** when
`introductoryOffer` is present, then "Subscribe" thereafter. Today's code
has no branch for this.

### 21. No share / referral entry points anywhere in the app
Indie health apps live and die on word-of-mouth. Add:
- A Share icon on each Peptide Detail (UIActivityViewController with
  "Check out the Peptide Bible card for %@: %@" + universal link)
- A "Share with a friend" row in Settings
- A `ShareableCardView` exists already (`Views/Shared/ShareableCardView.swift`)
  but isn't reachable from the live UI — wire it to the share button on
  Peptide Detail.

### 22. Frontier Radar source links are inconsistent
On Secret Lab, briefs show `Source` links via `Link()` (opens Safari).
But on Peptide Detail's "View sources →" section, sources open in-app
without an external-link affordance. Pick one pattern. Recommend: always
open in `SFSafariViewController` (in-app browser) for the research vibe —
keeps the user inside the app.

### 23. "Latest hype" framing is missing
Your stated positioning is "the app users come to for the latest updates".
Today, recency is not surfaced anywhere on Home: there's a "NEW INTEL · 3"
strip but it's the same 3 articles regardless of recency. Add a "Today" or
"This week" timestamp to each Lab brief and surface a "Updated 2d ago" tag
on every Peptide Detail header. Static catalogs feel dead; even fake-real
"updated" tags (driven by `publishedAt`) make the app feel alive.

### 24. Dynamic copy variations on Home hero
`homeHeroTitle` is computed but unused. Replace the static "Enter the
Peptidex" with: `"\(profile.firstGoal) radar is ready."` when a goal exists,
falling back to the generic. Already wired — just call `homeHeroTitle` in
the hero `Text(...)`.

### 25. Trending Cards row clips bottom of last card on small phones
On the Home scroll, the horizontal trending list extends right of frame
(visible "GHK…" cut off). Acceptable; typical pattern. But consider adding
a 24px right `Color.clear` spacer at the end so the last card doesn't sit
flush against the screen edge.

### 26. Home gear icon has no visual feedback on press
`topIconButton` uses `.buttonStyle(.plain)` with no `pressed` overlay. On
my third tap it took before showing settings, suggesting the user couldn't
tell the press registered. Add a `scaleEffect(0.95)` on press or use
`PBOutlineButtonStyle()` for state feedback.

### 27. Free vs locked clarity inside the list
Bible list uses a `FREE` badge for free peptides and a small lock icon for
locked. The visual weight is asymmetric — `FREE` is a green pill, lock is
a tiny gold glyph. Either both as pills (`FREE` green + `PRO` gold) or
both as glyphs. The current mix is noisy.

### 28. App copy quirks worth a final pass
- "Before it goes mainstream." (Lab eyebrow) repeats on Frontier Radar
  card on Home. Use only in one place.
- "top-secret peptide research" is on-brand for the Secret Lab teaser
  but reads gimmicky on the notif screen and possibly on the App Store
  listing — soften to "frontier" / "early-signal" wherever it sits next
  to medical content.
- Day strip on Track shows "May 4–10" but highlights Wed 6 with no copy
  about *what* happens on that day (no dose? rest day? streak day?). A
  one-word state under the date helps ("REST", "DOSE", "MISSED").

### 29. Onboarding "Skip" semantics
On Goals (step 3) and Current usage (step 4), tapping "SKIP" calls `onNext`
→ saves an empty selection. That's identical to "Continue" without
selection. Either:
- Hide SKIP on screens where the data is used downstream, or
- Make SKIP explicitly clear "I'll choose later" and route the user to the
  generic starter library.

### 30. No empty-state on Recent Logs in Track
`JourneyHomeView` shows the "RECENT LOGS" header even when the user has
zero logs. Hide the header until `recentLogs.isEmpty == false`, or replace
with a subtle empty-state illustration + "Your first dose log appears here."

---

## Onboarding — focused review

| # | Step | Verdict | Action |
|---|------|---------|--------|
| 1 | Welcome | Good. Strong hero. | Remove disabled back chevron. |
| 2 | Knowledge | Good. Three big options is the right pattern. | Keep. |
| 3 | Goals | **Insufficient — only 4 goals.** | Expand to all 10 from `GoalSearchView`, 2×5 grid. |
| 4 | Current usage | Solid. 8 peptides shown, more behind scroll. | Add "I'm new to peptides" opt-out chip. |
| 5 | Evidence preview | Cut. | Move into Get Started bullet. |
| 6 | Deep dive preview | Cut. | Move into Get Started bullet. |
| 7 | Journey preview | Cut. | Move into Get Started bullet. |
| 7 (alt) | Retatrutide teaser | Wrong phase labels. | Pick P3 or 24% Phase 2, not both. |
| 8 | Secret Lab teaser | Good idea, gimmicky copy. | Replace "top-secret" with "frontier". |
| 9 | Notifications | **Wrong title.** | Replace title; today says "Want access to top-secret peptide research?" |
| 10 | Get Started | **Doesn't reflect picks.** | Filter starter library by selected goals. |

Target after cuts: 7 steps, ~75 seconds median time-to-Bible.

---

## Rating prompt — focused review

Currently: never fires. After fixing #1 above, also:
- Don't prompt during the same session as a paywall view (defer 24h).
- Don't prompt within 30 days of a denied notification permission (signal
  the user is not enthusiastic).
- Add an in-Settings "Rate Peptide Bible" row that calls
  `SKStoreReviewController.requestReview()` directly (bypasses the
  3-per-year cap because it's user-initiated).
- Track these events for review-policy `shouldPrompt`:
  - 5 distinct peptide deep-dives → first prompt
  - 10 dose logs → second prompt
  - 14-day streak → third prompt
  - "Subscribed" event should *not* immediately trigger; wait 7 days
    post-subscribe so reviews come from converted, retained users.

---

## Monetization — focused review

| Surface | Today | Recommendation |
|---------|-------|----------------|
| Paywall plans | Annual $39.99 / Monthly $6.99 | + 7-day free trial on Annual, + Lifetime $79.99 one-time |
| Trial | None | 7-day free trial on yearly only |
| Anchoring | None | "Save 52%" + "$3.33/mo billed annually" badges |
| Social proof | Defined, not rendered | Insert testimonial above plan selector |
| Free tier | "3 starter peptides" copy | Match real catalog: 3 free profiles, 280 locked summaries |
| Paywall trigger | Tapping unlock banners | Add: 1) opening 4th locked detail in a session, 2) tapping any locked Lab brief, 3) finishing onboarding (1-time only, dismissable) |
| Restore | Footer link only | Also in Settings (App Store requirement) |
| Lifetime | Omitted | Ship; expect 15–25% of converters to pick it |
| Family Sharing | Not enabled in product config | Enable on lifetime, optional on subs |
| Welcome offer | None | "First-week unlock" — 1 peptide of choice unlocked free for 7 days, then locks |
| Share / referrals | None | Share button on every Detail; "Bring a friend, both get a month" later |
| App Store rating | Never prompted | See rating section above |

---

## Verdict

The bones are excellent. The "Peptidex" frame, dark/gold/blue palette,
score-and-rarity system, and Frontier Radar concept are genuine
differentiators in a category where every other app is a flat wiki.

But this build has a small number of *very visible* cracks (203 vs 283,
wrong notif title, sticky-header overlap, dead ReviewService) and a few
*invisible* monetization bleeds (no trial, no lifetime, no anchoring, no
share). Both clusters are < 1 day of work.

If you fix the P0s before ship and the P1s by 1.0.x, this is the kind of
launch that goes from "another peptide app" to one that holds attention.
Without those, ratings and conversion will under-perform what the design
quality deserves.
