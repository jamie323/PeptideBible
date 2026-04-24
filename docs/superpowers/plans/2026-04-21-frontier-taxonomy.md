# Frontier Taxonomy Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a Secret Lab frontier taxonomy with tier, truth signal, credibility, hype, and disclaimer handling across data and UI.

**Architecture:** Keep the core encyclopedia trust system unchanged and attach the new taxonomy to Secret Lab article records. Update the Secret Lab and news surfaces to render this metadata consistently, including graceful treatment of unconfirmed items with no primary source link.

**Tech Stack:** SwiftUI, local seeded content, XCTest

---

### Task 1: Lock taxonomy behavior in tests
- Add tests for Secret Lab article metadata, including one unconfirmed item with no primary source link.
- Add view model tests to verify frontier entries expose tier/truth metadata cleanly.

### Task 2: Extend the article model
- Add frontier tier, truth signal, credibility score, hype score, and disclaimer fields to `Article`.
- Keep the new fields optional for non-Secret-Lab content.

### Task 3: Seed the new Secret Lab content
- Upgrade `ArticleCatalog` entries to the new taxonomy.
- Add at least one unconfirmed/mythical item framed explicitly as unverified.

### Task 4: Rebuild Secret Lab and Intel surfaces
- Show the new taxonomy in `SecretLabView` and `IntelDropView`.
- Replace generic section buckets with verified/speculative/mythical framing.

### Task 5: Upgrade news/detail rendering
- Add tier/truth/credibility/hype/disclaimer treatment to the Secret Lab article cards and detail views.
- Ensure no-source items clearly state that no primary-source packet is linked yet.

### Task 6: Verify
- Run targeted tests first.
- Run the full test suite.
- Run a simulator build.
