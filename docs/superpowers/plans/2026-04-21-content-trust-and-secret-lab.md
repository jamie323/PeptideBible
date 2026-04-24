# Content Trust And Secret Lab Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace prototype peptide content with a source-backed content model, safer encyclopedia rendering, and a credible Secret Lab/watchlist foundation.

**Architecture:** Introduce explicit source and verification models in the local content layer, migrate seeded peptide records to use them, and update UI surfaces to render only source-backed dosage/safety information with disclaimers and provenance. Add prompt templates and lightweight documentation for initial seeding and weekly updates, keeping the current app on bundled content rather than a live backend.

**Tech Stack:** SwiftUI, SwiftData-adjacent local models, bundled seed content, Markdown docs, JSON/Swift seed structures, XCTest.

---

### Task 1: Add Source-Backed Content Models

**Files:**
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Models/Peptide.swift`
- Test: `/Users/jamiethomson/PeptideBible/PeptideBibleTests/PeptideContentTrustTests.swift`

- [ ] **Step 1: Write the failing test**

Create tests that assert the model can represent:
- a verification status
- one or more sources
- a dosage summary with an attached source requirement
- a Secret Lab flag / development stage

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -only-testing:PeptideBibleTests/PeptideContentTrustTests`

Expected: build/test failure because the new model types do not exist yet.

- [ ] **Step 3: Add the minimal content-trust model types**

Add:
- `VerificationStatus`
- `EvidenceBand`
- `DevelopmentStage`
- `PeptideSource`
- source-backed optional dosage/safety fields
- `lastVerifiedAt`
- `verificationStatus`
- `sourcePacket`

- [ ] **Step 4: Re-run the targeted tests**

Run the same test command.

Expected: targeted tests pass.

- [ ] **Step 5: Commit**

```bash
git add /Users/jamiethomson/PeptideBible/PeptideBible/Models/Peptide.swift /Users/jamiethomson/PeptideBible/PeptideBibleTests/PeptideContentTrustTests.swift
git commit -m "feat: add source-backed peptide content models"
```

### Task 2: Migrate Seed Data To Structured, Source-Backed Records

**Files:**
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Services/PeptideCatalog.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Services/SupabaseService.swift`
- Test: `/Users/jamiethomson/PeptideBible/PeptideBibleTests/PeptideCatalogTests.swift`

- [ ] **Step 1: Write the failing test**

Add tests that assert:
- shipped catalog count is truthful
- every peptide has a verification status
- free peptide dosage/safety only appears when explicitly sourced
- premium entries expose sources and verification metadata

- [ ] **Step 2: Run the targeted tests to verify they fail**

Run: `xcodebuild test -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -only-testing:PeptideBibleTests/PeptideCatalogTests`

Expected: failure because the current catalog does not provide the required metadata.

- [ ] **Step 3: Restructure the seed catalog**

Update `PeptideCatalog` so that:
- every record carries source links and dates
- dosage and safety fields are explicitly source-backed
- ranking/evidence language shifts to labeled signals rather than unexplained authority
- `shippedCount` remains truthful and consistent with the actual records

- [ ] **Step 4: Keep `SupabaseService` honest**

Ensure the service continues loading bundled content but no longer implies live backend authority.

- [ ] **Step 5: Re-run the targeted tests**

Run the same test command.

Expected: pass.

- [ ] **Step 6: Commit**

```bash
git add /Users/jamiethomson/PeptideBible/PeptideBible/Services/PeptideCatalog.swift /Users/jamiethomson/PeptideBible/PeptideBible/Services/SupabaseService.swift /Users/jamiethomson/PeptideBible/PeptideBibleTests/PeptideCatalogTests.swift
git commit -m "feat: migrate peptide catalog to source-backed records"
```

### Task 3: Make Encyclopedia And Secret Lab Render Trust Signals

**Files:**
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Encyclopedia/PeptideDetailView.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Encyclopedia/PeptideListView.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/SecretLab/SecretLabView.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/ViewModels/IntelDropViewModel.swift`
- Test: `/Users/jamiethomson/PeptideBible/PeptideBibleTests/PeptideDetailViewModelTests.swift`

- [ ] **Step 1: Write the failing test**

Add tests for the new rendering rules:
- unsourced dosage/safety fields are hidden
- verified peptides surface provenance and last-verified state
- Secret Lab candidates expose stage/evidence/watch rationale

- [ ] **Step 2: Run the tests to verify failure**

Run: `xcodebuild test -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -only-testing:PeptideBibleTests/PeptideDetailViewModelTests`

Expected: fail until the UI/view-model logic is updated.

- [ ] **Step 3: Update peptide detail rendering**

Make the detail page:
- show a concise educational disclaimer
- show source links / source count / last verified date
- only render dosage/safety when source-backed
- replace unsupported certainty with a neutral unavailable state

- [ ] **Step 4: Update list and Secret Lab surfaces**

Make list and watchlist screens:
- use evidence bands / stage labels instead of inflated claims
- avoid unsupported “most searched” / “scientific circles” style certainty
- preserve premium positioning without inventing depth

- [ ] **Step 5: Re-run the targeted tests**

Run the same test command.

Expected: pass.

- [ ] **Step 6: Commit**

```bash
git add /Users/jamiethomson/PeptideBible/PeptideBible/Views/Encyclopedia/PeptideDetailView.swift /Users/jamiethomson/PeptideBible/PeptideBible/Views/Encyclopedia/PeptideListView.swift /Users/jamiethomson/PeptideBible/PeptideBible/Views/SecretLab/SecretLabView.swift /Users/jamiethomson/PeptideBible/PeptideBible/ViewModels/IntelDropViewModel.swift /Users/jamiethomson/PeptideBible/PeptideBibleTests/PeptideDetailViewModelTests.swift
git commit -m "feat: render source-backed encyclopedia and secret lab trust signals"
```

### Task 4: Seed A Credible Secret Lab Set

**Files:**
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Services/ArticleCatalog.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/ViewModels/NewsFeedViewModel.swift`
- Test: `/Users/jamiethomson/PeptideBible/PeptideBibleTests/NewsFeedViewModelTests.swift`

- [ ] **Step 1: Write failing tests**

Add tests asserting that Secret Lab / intel entries:
- are tied to real named compounds
- include source-backed framing
- avoid unsourced “classified” style hype

- [ ] **Step 2: Run to verify failure**

Run: `xcodebuild test -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -only-testing:PeptideBibleTests/NewsFeedViewModelTests`

Expected: fail until catalog content is updated.

- [ ] **Step 3: Replace prototype intel copy**

Seed a smaller, source-backed watchlist around current credible candidates such as:
- Retatrutide
- Survodutide
- VK2735
- Petrelintide
- Pemvidutide

Attach source metadata and neutral rationale.

- [ ] **Step 4: Re-run tests**

Run the same targeted test command.

Expected: pass.

- [ ] **Step 5: Commit**

```bash
git add /Users/jamiethomson/PeptideBible/PeptideBible/Services/ArticleCatalog.swift /Users/jamiethomson/PeptideBible/PeptideBible/ViewModels/NewsFeedViewModel.swift /Users/jamiethomson/PeptideBible/PeptideBibleTests/NewsFeedViewModelTests.swift
git commit -m "feat: seed secret lab with source-backed emerging compounds"
```

### Task 5: Add Prompt Templates And Weekly Review Workflow

**Files:**
- Create: `/Users/jamiethomson/PeptideBible/docs/content/initial-seeding-prompt.md`
- Create: `/Users/jamiethomson/PeptideBible/docs/content/weekly-update-prompt.md`
- Create: `/Users/jamiethomson/PeptideBible/docs/content/source-policy.md`
- Create: `/Users/jamiethomson/PeptideBible/docs/content/weekly-review-checklist.md`

- [ ] **Step 1: Write the docs**

Document:
- allowed source hierarchy
- what the model may and may not infer
- exact initial seeding prompt
- exact weekly update prompt
- human review checklist before shipping content changes

- [ ] **Step 2: Review docs for contradictions**

Check that the prompts and source policy align with the approved spec and do not allow unsupported medical inference.

- [ ] **Step 3: Commit**

```bash
git add /Users/jamiethomson/PeptideBible/docs/content/initial-seeding-prompt.md /Users/jamiethomson/PeptideBible/docs/content/weekly-update-prompt.md /Users/jamiethomson/PeptideBible/docs/content/source-policy.md /Users/jamiethomson/PeptideBible/docs/content/weekly-review-checklist.md
git commit -m "docs: add source policy and prompt workflow for peptide content"
```

### Task 6: Full Verification

**Files:**
- Verify only

- [ ] **Step 1: Run focused tests**

Run:
`xcodebuild test -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -only-testing:PeptideBibleTests`

Expected: full test suite passes.

- [ ] **Step 2: Run a simulator build**

Run:
`xcodebuild build -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max'`

Expected: successful build.

- [ ] **Step 3: Record residual gaps**

If any content remains unsourced or intentionally held back, list it explicitly in the final summary rather than implying completion.
