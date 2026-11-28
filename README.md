# Label Check

**Label Check** is an iOS 17+ SwiftUI app that scans grocery barcodes (US-first via [Open Food Facts](https://world.openfoodfacts.org)) and gives a fast, honest read on how processed or ingredient-heavy a product is—not full calorie coaching.

> **Disclaimer:** Informational only. Not medical or dietary advice.

## Repository layout

```
.
├── LabelCheckCore/          # Swift package — models, OFF/USDA clients, processing score
├── ios/                     # Xcode app (SwiftUI, VisionKit, StoreKit 2)
│   ├── LabelCheck.xcodeproj # Open directly in Xcode
│   └── project.yml            # Optional: regenerate with XcodeGen
├── README.md
└── .gitignore
```

## Requirements

- macOS with **Xcode 15+**
- iOS 17+ device or simulator (barcode scanning needs a real device for best results)
- Optional: [XcodeGen](https://github.com/yonaskolb/XcodeGen) to (re)generate the Xcode project

## Quick start

1. Open `ios/LabelCheck.xcodeproj` in Xcode.

   To regenerate the project from `ios/project.yml`: `brew install xcodegen && cd ios && xcodegen generate`.

2. Select the **LabelCheck** target → **Signing & Capabilities** → choose your **Team**.

3. Run on a device or simulator (`⌘R`).

4. **StoreKit testing:** Edit the scheme → Run → Options → StoreKit Configuration → `LabelCheck.storekit`.

## Core loop

1. **Scan** or enter a UPC/EAN → product card (photo when available).
2. **Processing score** (0–100) from NOVA + ingredient-count heuristics in `LabelCheckCore`.
3. **Pantry shelf** — save scans (free cap: **15** items).
4. **Better swap** — lightweight text tips (no second API).

## APIs

| Source | Use |
|--------|-----|
| Open Food Facts | Primary product lookup by barcode |
| USDA FoodData Central | Optional enrichment when OFF lacks ingredients (API key in Settings) |

**User-Agent:** `LabelCheck/1.0 (iOS; https://github.com/labelcheck/labelcheck; support@labelcheck.app)`

Attribution and User-Agent are shown under **Settings → Data sources**.

## Monetization (StoreKit 2)

| Tier | Product IDs |
|------|-------------|
| Free | 15 pantry items, basic score |
| Pro | `labelcheck.pro.monthly`, `labelcheck.pro.yearly` — unlimited shelf, scan history, share card, flagged ingredients |

Configure matching subscriptions in App Store Connect before release.

## Tests

```bash
cd LabelCheckCore && swift test
```

Unit tests cover barcode normalization and processing score behavior.

## Bundle ID

`com.labelcheck.app`

## Accessibility

- **Dynamic Type** via `LabelCheckTypography.scalable` on Settings, primary buttons, and pantry rows
- **VoiceOver** labels/hints on tabs, scan, pantry swipe-delete, score card, and settings
- **Reduce Motion** honored in onboarding, paywall, product score reveal, and success pulse
- **Contrast** tokens in `LCAccessibility` (secondary text opacity on Paper background)
- **VoiceOver QA:** [`ios/LabelCheck/Resources/VoiceOverChecklist.md`](ios/LabelCheck/Resources/VoiceOverChecklist.md)

**Flagged ingredients** are stored in SwiftData (`FlaggedIngredient`); legacy `UserDefaults` lists migrate on first launch after update.

## Legal

- [Privacy Policy](docs/privacy.md) · [Terms of Use](docs/terms.md) (in-app links open these on GitHub until you host on a custom domain)

Product data © contributors to Open Food Facts (ODbL). USDA data via FoodData Central when enabled. Label Check does not provide medical, diagnosis, or treatment guidance—always verify packaging and consult qualified professionals for dietary needs.