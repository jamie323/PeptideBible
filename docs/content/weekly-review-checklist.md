# Weekly Review Checklist

## Before Running The Update

- Gather fresh source packets from approved primary sources only.
- Remove duplicates and stale links.
- Confirm any sponsor source is medical or trial-facing, not marketing fluff.

## During Review

- Check each proposed addition for at least one credible public signal.
- Confirm development stage from the actual source, not inferred language.
- Confirm approved-use claims from FDA/DailyMed when relevant.
- Reject any dosage field that is not explicitly grounded in the source packet.
- Reject any safety field that reads more certain than the source supports.
- Reject any popularity language that sounds like user analytics unless real analytics exist.

## Secret Lab Review

- Ask why this compound belongs on the watchlist right now.
- Confirm the reason is dateable and public.
- Prefer named programs with trial records over anonymous “emerging peptides.”
- Remove entries that have gone stale or lost their clear signal.

## Before Shipping

- Confirm each non-draft peptide has `lastVerifiedAt`.
- Confirm each visible dosage/safety field has an attached source.
- Confirm UI copy says educational, not medical advice.
- Confirm all source URLs open successfully.
- Spot-check the top free profiles manually in the app.

## If Anything Feels Weak

- downgrade to `draft`
- hide dosage/safety
- add a review flag
- do not ship the change until the source packet is strong enough
