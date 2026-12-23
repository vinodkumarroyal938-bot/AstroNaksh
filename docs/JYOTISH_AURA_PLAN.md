# Jyotish Aura — Product and Delivery Plan

Jyotish Aura is a cross-platform Vedic astrology and numerology application based on the existing AstroNaksh Flutter project.

## Product direction
- Platforms: Android and responsive Web (shared Flutter codebase), plus a standalone public website.
- Visual identity: royal purple, warm gold, deep ink backgrounds, accessible contrast.
- Languages: English, Hindi, Kannada and Telugu.
- Membership: free core experience with optional premium features. Entitlements must be enforced by a trusted backend before any paid release.
- Privacy: keep birth profiles and chart calculations on-device by default. Any optional AI request must clearly disclose what data is sent and obtain consent.

## Existing foundation verified
- Flutter application with Android and Web platform folders.
- Vedic chart and KP calculation capabilities documented by the upstream project.
- Bundled Jyotish calculation package and Swiss Ephemeris assets.
- Local SQLite-oriented data architecture and offline-first city lookup described in the project documentation.

## Delivery phases

### Phase 1 — Identity and platform baseline
- [x] Create dedicated branding branch.
- [x] Set application title to Jyotish Aura in Flutter.
- [x] Update Android launcher label and Web metadata.
- [x] Rebrand repository README and add Android build instructions.
- [ ] Replace launcher and web icons with approved Jyotish Aura artwork.
- [ ] Run Flutter formatting, static analysis and Android/Web release builds.

### Phase 2 — Website and user experience
- [x] Create responsive Jyotish Aura public website.
- [x] Add English, Hindi, Kannada and Telugu website translations.
- [x] Add royal-purple and warm-gold responsive dashboard preview.\n- [x] Add journey overview, free/premium roadmap, FAQ and project CTA sections.\n- [x] Persist website language and theme preferences locally.\n- [x] Add keyboard navigation, focus states, reduced-motion support and social metadata.
- [x] Add GitHub Pages deployment workflow with a pull-request validation gate.
- [x] Audit existing Flutter entry point, routes, settings persistence and dashboard/birth-input screens before localization changes.
- [ ] Add automated localization and browser interaction tests.\n- [ ] Verify the website in desktop and mobile browsers before publishing.
- [x] Add persisted English/Hindi/Kannada/Telugu locale selection and Flutter framework localization delegates.
- [ ] Migrate app-owned strings into reviewed ARB translations; see `docs/APP_LOCALIZATION.md`.
- [ ] Add first-run onboarding and birth-profile management.
- [ ] Run browser smoke tests and Flutter platform builds.

### Phase 3 — Astrology experience
- [ ] Connect existing chart calculations to a guided birth-chart flow.
- [ ] Present Kundali, divisional charts, Nakshatra, Dasha and KP results with explanations.
- [ ] Add daily Panchang and transit summaries.
- [ ] Add numerology views with transparent calculation methods.
- [ ] Label interpretive astrology content as cultural/spiritual guidance, not scientific certainty or guaranteed outcomes.

### Phase 4 — AI and language
- [ ] Design opt-in AI explanations that do not replace the calculation engine.
- [ ] Minimize personal birth data sent to external services; avoid sending it unless required and consented to.
- [ ] Connect reviewed translations to the Flutter app.
- [ ] Include a non-AI/offline fallback for core chart features.

### Phase 5 — Membership and release
- [ ] Define free versus premium entitlements.
- [ ] Add secure server-side subscription validation before enabling paid access.
- [ ] Add privacy policy, terms, data export and account/data deletion flows if accounts are introduced.
- [ ] Add automated tests and CI builds for Android and Web.
- [ ] Produce signed Android release artifacts and deploy the Web build after testing.

## Release safeguards
- Preserve upstream GPL-3.0 license notices and comply with source-distribution requirements for derivative releases.
- Never promise that astrology predicts health, financial, legal or other high-stakes outcomes.
- Do not launch payments until entitlement verification, refund handling and store compliance are implemented.
- Do not claim that an APK or hosted website is ready until a reproducible build and smoke test succeed.
