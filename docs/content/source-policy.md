# Peptide Content Source Policy

## Purpose

This project treats source quality as a product requirement. OpenAI may help structure content, but it is never the factual authority for shipped peptide claims.

## Allowed Source Hierarchy

Use sources in this order of trust:

1. ClinicalTrials.gov
2. FDA labeling, FDA decision materials, DailyMed
3. Peer-reviewed papers discoverable through PubMed
4. Sponsor trial pages or sponsor medical releases
5. Orientation-only references for internal research

Wikipedia may help orient a researcher, but it must never be the final authority for shipped content.

## Fields That Require Sources

Do not ship these fields without at least one attached source:

- mechanism summary
- development stage
- approved-use status
- administration routes
- dosage summary
- safety summary
- evidence framing
- popularity signal
- Secret Lab rationale

If a field is unsupported, set it to `null`, remove it from the UI, or mark the record as `draft`.

## Verification Status

Use one of these values on every peptide:

- `verified`
- `partially_verified`
- `draft`
- `blocked`

Rules:

- `verified`: core claims and any visible dosage/safety text are source-backed
- `partially_verified`: some factual framing is source-backed, but dosage or safety may still be withheld
- `draft`: only high-level editorial framing should be visible
- `blocked`: content should not ship until a conflict or trust issue is resolved

## Dosage And Safety Rule

Dosage may be shown only when:

- the copy is explicitly source-backed
- the source is recorded in the peptide record
- the UI includes the educational/non-medical disclaimer

Safety text follows the same rule.

## LLM Usage Rule

OpenAI may:

- extract structure from supplied source packets
- normalize field wording
- summarize conservatively
- flag missing evidence or conflicting sources

OpenAI may not:

- invent sources
- infer dosage from community norms
- infer safety from marketing claims
- decide that a peptide is “popular” without supplied evidence
- act as the source of truth

## Secret Lab Rule

Secret Lab entries must have a public signal, such as:

- an active or recently updated ClinicalTrials.gov record
- a recent peer-reviewed publication
- a meaningful program milestone
- a credible sponsor-linked development signal

If the best explanation for an entry is “people on the internet think this is cool,” it should not ship.
