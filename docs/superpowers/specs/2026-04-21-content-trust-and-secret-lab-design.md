# Peptide Bible Content Trust And Secret Lab Design

## Goal

Rebuild the encyclopedia and Secret Lab content layer so the app ships only source-backed peptide information, clearly labels evidence quality, avoids unsupported medical-style claims, and uses LLMs only as structured extraction/summarization helpers rather than as factual authorities.

## Why This Change Is Needed

The current app ships a small local catalog with hand-authored overview, dosage, safety, evidence, and popularity fields. That is acceptable for a prototype, but it is not strong enough for a health-adjacent App Store product that presents itself as a research reference and a premium “Secret Lab” watchlist.

The main risks are:

- unsourced dosage and safety content
- hand-authored evidence and popularity scores presented as if they are authoritative
- product copy implying a larger or more rigorously verified database than the app actually ships
- Secret Lab content that sounds current and scientific without a formal sourcing policy

## Product Direction

The app should position itself as:

- a curated peptide research reference
- an evidence-labeled watchlist for emerging compounds
- an educational tracker, not a medical authority

The app should not position itself as:

- a clinician-grade treatment database
- a source of medical advice
- a place where dosage or safety information appears without explicit provenance

## Core Rules

### 1. Sources Rule

Every factual peptide field that could influence health decisions must be backed by at least one recorded source.

This includes:

- mechanism
- development stage
- approved indication
- administration route
- dosage summary
- safety summary
- evidence framing
- popularity signal
- Secret Lab rationale

If a field cannot be supported by the source packet, the field should be blank, locked, or replaced with a neutral “source-backed details not yet available” state.

### 2. Source Hierarchy

Accepted source classes, in priority order:

1. ClinicalTrials.gov
2. FDA label / FDA decision materials / DailyMed
3. peer-reviewed papers discoverable through PubMed
4. sponsor trial pages or sponsor medical releases
5. high-quality encyclopedia references only for orientation, never as the final authority

Wikipedia may be used for internal orientation during research, but no shipped field should cite or depend on it as the final source of truth.

### 3. LLM Role Rule

OpenAI may help with:

- extracting structured data from provided source packets
- normalizing inconsistent source language
- generating neutral summaries from cited material
- flagging conflicts between sources
- proposing candidate Secret Lab entries for human review

OpenAI may not be treated as:

- the original source of peptide facts
- the authority for dosage
- the authority for safety
- the authority for popularity
- the authority for “what scientists think” without supplied evidence

### 4. Medical Safety Rule

Dosage may be shown only if:

- a source is attached
- the copy is framed as educational reference information
- the app includes a clear non-medical disclaimer

Safety text must be similarly source-backed and framed as educational information rather than advice.

## Content Model

Each peptide record should move toward a source-backed schema.

### Required fields

- `canonicalName`
- `aliases`
- `category`
- `isFree`
- `isSecretLabCandidate`
- `summary`
- `mechanismSummary`
- `developmentStage`
- `evidenceLevel`
- `approvedUseStatus`
- `administrationRoutes`
- `dosageSummary`
- `safetySummary`
- `whyItMatters`
- `popularitySignal`
- `sourcePacket`
- `lastVerifiedAt`
- `verificationStatus`
- `confidenceNotes`

### Source packet

Each peptide should store one or more structured sources:

- `sourceType`
- `title`
- `publisher`
- `url`
- `publishedDate`
- `retrievedDate`
- `notes`

### Verification status

Use a small explicit enum:

- `verified`
- `partiallyVerified`
- `draft`
- `blocked`

Only `verified` and select `partiallyVerified` content should ship to end users.

## Free vs Premium Positioning

Premium should continue to mean “more depth,” but the depth must be source-backed.

The paywall and premium locks should stop implying unsupported hidden detail. Instead, premium should unlock:

- full source-backed encyclopedia entries
- source links and evidence framing
- Secret Lab watchlists with explicit rationale
- richer research summaries and watch notes
- advanced tracking surfaces

## Secret Lab Definition

Secret Lab should mean a curated watchlist of emerging compounds that are publicly observable in credible scientific or clinical-development channels.

An entry qualifies when it has at least one of:

- active or recently updated ClinicalTrials.gov record
- recent peer-reviewed publication
- meaningful phase change or program milestone
- notable mechanism differentiation with credible supporting documentation

Secret Lab should never be “cool-sounding experimental peptide” with no source packet.

## Initial Secret Lab Seeding

The first seeded list should favor compounds with visible public signal and active discussion in clinical-development circles.

Initial candidate set:

- Retatrutide
- Survodutide
- VK2735
- Petrelintide
- Pemvidutide

These are examples of what should be tracked, not a permanent final list.

## Popularity And Ranking

The current hand-authored `popularityRank` and `evidenceScore` should not be treated as authoritative truth.

Replace or reframe them as derived signals:

### Evidence

Evidence should become a labeled band driven by source quality, not by a mysterious manual number.

Suggested bands:

- `approved_human_use`
- `late_stage_clinical`
- `mid_stage_clinical`
- `early_stage_clinical`
- `preclinical`
- `unclear`

### Popularity

Popularity should be derived from observable signals, for example:

- active late-stage trial presence
- recent major trial updates
- recent FDA or label changes
- multiple recent peer-reviewed publications
- sponsor milestone activity

The app may still surface a “trending” list, but it must not claim “most searched this week” unless real search analytics exist. Until then, use neutral wording such as “watchlist momentum” or “research attention.”

## Data Storage Strategy

The current app uses bundled seed data. That is acceptable for an initial trust rebuild if the local seed files become structured and source-backed.

Recommended near-term structure:

- a local JSON or Swift seed file for peptide records
- a local JSON or Swift seed file for source packets
- deterministic mapping between peptide entries and sources

The backend can come later. Trust and structure come first.

## Prompting Design

### Initial seeding prompt

The seeding prompt must instruct the model to use only supplied source packets and return structured JSON. Unsupported fields must be null.

### Weekly update prompt

The weekly update prompt must compare existing records against fresh primary-source packets and return additions, updates, Secret Lab changes, and flags.

### Prompt constraints

All prompts should require:

- no unsupported claims
- no medical advice
- explicit nulls for unknown fields
- conflict notes when sources disagree
- clear separation of approved uses from investigational uses

## Weekly Update Workflow

The weekly content refresh should be reviewable and conservative.

Suggested pipeline:

1. Collect fresh source packets from allowed primary sources.
2. Ask the model for structured additions, updates, Secret Lab changes, and flags.
3. Store proposed changes as a review artifact.
4. Apply only accepted changes to shipped content.
5. Update `lastVerifiedAt` and `verificationStatus`.

This should be auditable rather than automatic silent mutation.

## UX Changes

### Encyclopedia

- show source-backed evidence labels
- show source links
- show “last verified” date
- hide unsupported dosage/safety fields until sourced

### Secret Lab

- show why a compound is being watched
- show stage and evidence label
- show key sources
- show “watch item” framing instead of certainty

### Disclaimers

Add a visible educational-use disclaimer on relevant detail views and Secret Lab surfaces. Keep it concise and consistent.

## Implementation Phases

### Phase 1: Safety and truth alignment

- remove or hide unsupported dosage/safety copy
- reframe misleading encyclopedia and Secret Lab copy
- add source and disclaimer placeholders

### Phase 2: Source-backed schema

- add source packet model
- add verification status
- migrate local seed data into structured verified records

### Phase 3: Prompt-driven content tooling

- add initial seeding prompt docs
- add weekly refresh prompt docs
- add a local reviewable content generation pipeline

### Phase 4: Secret Lab quality pass

- seed a small credible watchlist from primary sources
- label stage and evidence quality
- remove unsourced hype

## Success Criteria

This work is successful when:

- no peptide detail page presents dosage or safety text without a source path
- no UI copy implies a 500-item or fully validated database unless that becomes true
- Secret Lab entries are traceable to real sources
- popularity/trending language matches actual implementation
- LLM prompts explicitly forbid unsupported inference
- the repo contains a maintainable weekly refresh workflow

## Recommended First Implementation Slice

Start with the smallest safe slice:

1. truth-align the shipped copy
2. add a source-backed peptide content schema
3. create prompt templates and review artifacts for initial seeding and weekly updates
4. seed a small high-confidence Secret Lab set from primary sources

That gets the app from “interesting prototype” to “defensible research product foundation.”
