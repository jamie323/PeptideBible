# Frontier Taxonomy Design

## Goal
Give Secret Lab a clear split between trustworthy frontier research and explicitly speculative or mythical items, without weakening the stricter source-backed rules used in the core peptide encyclopedia.

## Product Shape
- The core encyclopedia stays strict and source-backed.
- Secret Lab becomes the looser, future-facing layer.
- Secret Lab items carry four visible signals:
  - frontier tier
  - truth signal
  - credibility score
  - hype score

## Frontier Tiers
- Verified Frontier
- Speculative Frontier
- Mythical / Unconfirmed

## Truth Signals
- Verified
- Partially Verified
- Weak Evidence
- Anecdotal
- Unconfirmed
- Blocked / Regulatory Risk

## UX Rules
- Secret Lab cards and detail views must show the frontier tier and truth signal.
- Credibility and hype are visible as compact numeric indicators.
- If an item has no source URL, the UI must say that no primary source packet is linked yet.
- Every Secret Lab detail view includes a frontier disclaimer explaining that the section is educational and not medical guidance.

## Data Rules
- These fields belong on Secret Lab/news article records rather than on the stricter encyclopedia peptide model.
- Non-Secret-Lab articles can leave frontier metadata empty.
- Mythical or unconfirmed items are allowed, but they must be labeled explicitly and never show sourced-medical-style dosage guidance.

## Seed Content Direction
- Existing named public programs such as retatrutide, survodutide, VK2735, petrelintide, pemvidutide, and eloralintide should sit in verified/speculative frontier tiers depending on evidence depth.
- User-mentioned rumor names like Brenipatide can exist only as unconfirmed entries when no primary-source packet can be verified.
