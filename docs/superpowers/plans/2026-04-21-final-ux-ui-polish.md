# Final UX/UI Polish Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run a simulator-first polish pass across the live app, fix the highest-signal UX/UI issues, verify the app, and prepare the next TestFlight upload.

**Architecture:** Use existing screenshot-route support to inspect the major app surfaces in simulator, land only focused view-layer adjustments, and keep the behavioral/data architecture intact. Changes should stay mostly within SwiftUI view files and only touch supporting view models or helpers if needed for presentation quality.

**Tech Stack:** SwiftUI, XcodeGen, XCTest, iOS Simulator, xcodebuild

---

### Task 1: Capture Current State

**Files:**
- Create: `/Users/jamiethomson/PeptideBible/tmp/final-polish/`
- Inspect: `/Users/jamiethomson/PeptideBible/PeptideBible/Utilities/AppLaunchRoute.swift`

- [ ] Boot the main simulator and launch the app into each major route.
- [ ] Capture screenshots for onboarding, home, encyclopedia, detail, goal search, journey, news, secret lab, and paywall.
- [ ] Review those screenshots and write down the 3-8 highest-signal issues only.

### Task 2: Land Focused View Polish

**Files:**
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Onboarding/*.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Home/*.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Encyclopedia/*.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/GoalSearch/*.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Journey/*.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/News/*.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/SecretLab/*.swift`
- Modify: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Subscription/*.swift`
- Modify if needed: `/Users/jamiethomson/PeptideBible/PeptideBible/Views/Shared/*.swift`

- [ ] For each chosen issue, write or update the smallest relevant test first if behavior changes.
- [ ] Apply only focused UI/UX edits that improve spacing, hierarchy, readability, CTA clarity, and trust framing.
- [ ] Keep premium wording, frontier labels, and disclaimers aligned across screens.

### Task 3: Recheck in Simulator

**Files:**
- Update screenshots under: `/Users/jamiethomson/PeptideBible/tmp/final-polish/`

- [ ] Relaunch the changed routes in simulator.
- [ ] Capture refreshed screenshots for the touched screens.
- [ ] Confirm the original issues are actually improved and no new awkwardness was introduced.

### Task 4: Verify and Prepare Delivery

**Files:**
- Modify if needed: `/Users/jamiethomson/PeptideBible/project.yml`
- Regenerate if needed: `/Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj`

- [ ] Run `xcodebuild test -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max' -only-testing:PeptideBibleTests`
- [ ] Run `xcodebuild build -project /Users/jamiethomson/PeptideBible/PeptideBible.xcodeproj -scheme PeptideBible -destination 'platform=iOS Simulator,name=iPhone 17 Pro Max'`
- [ ] If the polish changed app code, bump the build number and upload the fresh build to TestFlight.
