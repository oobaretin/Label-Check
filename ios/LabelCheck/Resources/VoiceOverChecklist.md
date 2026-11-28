# Label Check — VoiceOver walkthrough checklist

Use this on a **physical device** with **Settings → Accessibility → VoiceOver** on.  
Recommended order: top to bottom. Mark each item when the spoken label matches intent.

## App launch & tabs

| # | Action | Expected VoiceOver |
|---|--------|-------------------|
| 1 | Open app | Onboarding **or** main tabs visible |
| 2 | Swipe through tab bar | **Scan tab** — hint mentions barcode |
| 3 | | **Pantry tab** — hint mentions saved products |
| 4 | | **Settings tab** — hint mentions preferences |

## Onboarding (fresh install)

| # | Action | Expected |
|---|--------|----------|
| 5 | Focus brand header | **Label Check. Know the label.** |
| 6 | Swipe to page content | Icon, title, body read in order |
| 7 | Activate **Continue** / **Get started** | One primary button; success haptic on finish |

## Scan

| # | Action | Expected |
|---|--------|----------|
| 8 | Scan tab | **Barcode scanner** (device) or camera unavailable message |
| 9 | **Enter barcode manually** | Field: **Barcode number** |
| 10 | **Look up product** | Button activates; **Looking up product, barcode …** during load |
| 11 | After success | Product detail: **name, barcode** on hero |

## Product detail

| # | Action | Expected |
|---|--------|----------|
| 12 | Processing score | **Score N out of 100**; value = band name |
| 13 | Ingredients control | Expand/collapse; list readable |
| 14 | **Save to pantry** | Bottom primary button; pulse on success |
| 15 | Pro: flagged hits | Warnings for matched flag names |

## Pantry

| # | Action | Expected |
|---|--------|----------|
| 16 | Empty pantry | Empty state + **Scan a product** |
| 17 | Saved row | **Name, score, band** |
| 18 | Swipe row left | **Remove [name]**; **Delete** accessibility action |
| 19 | After delete | **Removed …** toast with **Undo** |

## Settings

| # | Action | Expected |
|---|--------|----------|
| 20 | Data sources | OFF link hint: opens Safari |
| 21 | USDA toggle | Hint explains sparse-label enrichment |
| 22 | API key field | **USDA… API key** — on device only |
| 23 | Pro: add flag | **Add flagged ingredient** |
| 24 | **Upgrade to Pro** | Hint: subscription plans |

## Paywall (optional)

| # | Action | Expected |
|---|--------|----------|
| 25 | Open Pro sheet | Features then plans; **Continue with [plan]** primary |

## Reduce Motion (regression)

| # | Action | Expected |
|---|--------|----------|
| 26 | Enable **Reduce Motion** | Onboarding/paywall/score reveal — no blur stagger |
| 27 | Save to pantry | Haptic only; no scale pulse |

---

**Pass criteria:** All critical paths (8–14, 16–18, 20–23) read clear, unambiguous labels; no silent controls on primary flows.

**Test barcode (simulator):** `036000291452` (manual entry) or any valid OFF UPC.