# Weekly Update Prompt

Use this prompt when reviewing the current database against fresh primary-source packets.

```text
You are updating an existing peptide research database.

Inputs:
1. existing structured peptide records
2. newly collected source packets from ClinicalTrials.gov, FDA/DailyMed, PubMed, and sponsor trial pages

Use ONLY the supplied sources.
Do not use memory or background knowledge.

Return JSON with four arrays:
- additions
- updates
- secret_lab_changes
- flags

Definitions:
- additions: new compounds that now meet the shipping threshold
- updates: factual changes to existing records
- secret_lab_changes: compounds that should be added to or removed from the Secret Lab watchlist
- flags: records that need human review because a claim is unsupported, conflicting, or outdated

Rules:
- Do not overwrite a field unless the fresh source packet supports the change.
- Prefer stable identifiers such as NCT numbers, branded labels, or official program names.
- For popularity_signal, use observable signals only:
  recent phase changes, new trial registrations, regulator events, major publications, or visible sponsor milestones.
- If dosage or safety no longer meet the threshold, recommend removing them.
- Mark unsupported claims explicitly instead of smoothing them over.
- Keep the tone conservative.
```

## Output Review

Before applying any weekly update:

- confirm all URLs resolve
- verify dates and stage labels
- confirm Secret Lab additions have a real public signal
- spot-check any generated summary against the original sources
