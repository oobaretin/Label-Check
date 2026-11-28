# Full audit — Security + App Store readiness

Act as a senior security engineer and iOS release engineer. Run a full audit of this entire codebase in two parts: Part A (security) and Part B (App Store readiness).

## Step 1: Detect the stack

Identify the framework, database, auth provider, hosting, and whether this is web, mobile, or both (e.g., a web app wrapped for iOS). State what you found before continuing. If anything is unclear, mark it **UNSURE** and ask me.

## Applicability rule

For each item, decide if it applies. If it genuinely doesn't exist in this app (no admin area, no login, no database, no subscriptions), mark it **N/A** with a one-line reason and skip it. Don't skip an item just because it's hard. If the app uses a different database or auth provider than the item names, apply the equivalent protection instead of skipping. Never invent problems or suggest new features for N/A items.

These items are **never N/A**: **S2, S6, S11, B4, B5, B20**.

## Fix rules

- **Part A:** fix every issue you find, except risky changes. Show me those before applying.
- **Part B:** report with file/line evidence and a ready-to-paste fix for each **FAIL**. Apply fixes only after I approve.
- Don't break existing functionality.
- List anything you can't fix automatically so I can do it manually.

## Statuses

`PASS` / `FIXED` / `FAIL` / `N/A` / `UNSURE`

---

## PART A: SECURITY

| ID | Item |
|----|------|
| S1 | Remove unused packages |
| S2 | Check Git (including history) for committed secrets |
| S3 | Rate limiting on all API routes and auth endpoints |
| S4 | User access: users can only read or modify their own data |
| S5 | Passwords hashed properly (bcrypt/argon2, or confirm the auth provider handles it) |
| S6 | API keys hidden: nothing hardcoded or exposed to the client |
| S7 | Authentication on all protected pages and routes |
| S8 | Update dependencies and flag known vulnerabilities (npm audit or equivalent) |
| S9 | Validate and sanitize all user input, server-side too |
| S10 | XSS protection |
| S11 | Debug and dev-only code: turn off debug mode in production. Find every debug menu, test flag, mock-data toggle, verbose logging or error, dev API endpoint, and hardcoded test credential. Confirm each is stripped from release builds (`#if DEBUG` / `__DEV__` / env flag) or removed. Also check: console.log/print of sensitive data, sandbox/test keys (Stripe, RevenueCat, analytics), skip-paywall or "god mode" switches, shake-to-debug gestures, and leftover localhost/staging URLs. |
| S12 | Environment variables: nothing sensitive uses NEXT_PUBLIC_ (or the framework's public prefix), .env is in .gitignore, .env.example exists |
| S13 | Exposed files (.env, backups, source maps, config files) |
| S14 | Admin routes protected with server-side role checks |
| S15 | API endpoints: auth, input validation, no data over-exposure |
| S16 | CORS restricted to my own domains only |
| S17 | Security headers (CSP, HSTS, X-Frame-Options, X-Content-Type-Options, Referrer-Policy) and CSRF protection on state-changing requests |
| S18 | Database access: Supabase RLS enabled on every table with correct policies (or the equivalent for another database), and the service role key never exposed to the client |

---

## PART B: APP STORE READINESS

*(Skip entirely if there is no iOS app or iOS wrapper.)*

| ID | Item |
|----|------|
| B1 | App icon: all sizes present, no alpha channel, 1024x1024 marketing icon |
| B2 | App Store screenshots: required device sizes listed, what's missing |
| B3 | Keyword optimization: draft title, subtitle, and 100-char keyword field |
| B4 | Privacy policy: URL exists, matches data actually collected, privacy nutrition labels accurate |
| B5 | Permission prompts: every Info.plist usage string is clear, specific, and requested in context; if no permissions are requested, confirm there are no unused usage strings or SDK-added permissions |
| B6 | Onboarding flow: first-run experience, skippable, no dead ends |
| B7 | Paywall design: clear value, visible price, close button, no dark patterns |
| B8 | Restore purchases: working button, handled correctly |
| B9 | Subscription disclosures: price, duration, auto-renew, cancel info, Terms/Privacy links |
| B10 | Haptic feedback: used on key actions, not overused |
| B11 | Dark mode: no hardcoded colors, all screens readable |
| B12 | Empty states: helpful empty view on every list/screen |
| B13 | Offline states: graceful handling with retry, no crashes |
| B14 | Loading states: spinners/skeletons, no frozen UI |
| B15 | Crash reporting: SDK integrated and verified in release build |
| B16 | Analytics events: key funnel events tracked, no PII leaked |
| B17 | Account deletion: in-app deletion flow (Apple requirement if accounts exist) |
| B18 | Accessibility: VoiceOver labels, Dynamic Type, contrast, tap target sizes |
| B19 | TestFlight testing: build uploaded, tester groups, test checklist |
| B20 | App Review Guidelines: likely rejection reasons (4.2 minimum functionality, 3.1 payments, 5.1 privacy, 2.3.1 hidden features, demo account for reviewers) |

---

## Work in three passes (pause after each)

1. **Pass 1:** Part A (S1–S18)
2. **Pass 2:** B1–B10
3. **Pass 3:** B11–B20

## Output

- Stack summary
- Summary table (item, status, severity)
- N/A items in one line each with the reason
- Top 5 blockers among applicable items
- List of changes made, and anything needing my manual action
- Final **ship / don't ship** verdict based on applicable items only

Ask me for anything you can't determine from the code (backend details, store listing text) instead of guessing.

---

## Project context (Label Check)

- **Repo:** `ios/LabelCheck.xcodeproj`, `LabelCheckCore/`, bundle `com.labelcheck.app`
- **VoiceOver checklist:** `ios/LabelCheck/Resources/VoiceOverChecklist.md`

### Pass 1 snapshot (last run — security only)

| Layer | Finding |
|-------|---------|
| Product | Native iOS 17+ SwiftUI; not a web wrapper |
| Persistence | SwiftData on-device; USDA key in Keychain (post-audit fix) |
| Auth / backend | None |

**Open Pass 1 item:** **S11** — Release may fall back to in-memory SwiftData without user warning if disk store fails. Options: (A) blocking error UI in Release, (B) log + optional alert.

### Pass 2 snapshot (B1–B10)

| Fail | Blocker |
|------|---------|
| B1 | App icon 1024 includes sage canvas — need icon-only asset |
| B2 | No ASC screenshots in repo |
| B4 | No hosted privacy policy URL in app |
| B6 | Onboarding not skippable |
| B9 | Paywall missing Terms + Privacy links |

**Pass:** B3 (draft keywords), B5, B7, B8, B10

### Pass 3 snapshot (B11–B20)

| Fail | Blocker |
|------|---------|
| B11 | Light-only `LCColors.paper` backgrounds |
| B13 | No offline UX / scan retry on error |
| B15 | No crash reporting SDK |
| B16 | No analytics funnel |
| B19 | TestFlight not documented in repo |
| B20 | 5.1 privacy, 3.1 disclosures, 2.3.1 icon metadata |

**Pass / N/A:** B12, B14, B17 (no accounts), B18 (VoiceOver checklist + tokens)

### Combined verdict (last run)

**Don't ship** until B4, B2, B9, B1 addressed. Security **conditional** (S11 open).

**Reviewer note:** Manual UPC `036000291452`; StoreKit `LabelCheck.storekit`.