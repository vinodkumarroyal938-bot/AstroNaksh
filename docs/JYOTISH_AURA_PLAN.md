# Jyotish Aura — Product and Delivery Plan

Jyotish Aura is a cross-platform Vedic astrology and numerology application based on the existing AstroNaksh Flutter project.

## Product direction

- Platforms: Android and responsive Web (shared Flutter codebase).
- Visual identity: royal purple, warm gold, deep ink backgrounds, accessible contrast.
- Languages: English foundation, followed by Hindi and Kannada; Telugu can follow after translation review.
- Membership: free core experience with optional premium features. Entitlements must be enforced by a trusted backend before any paid release.
- Privacy: keep birth profiles and chart calculations on-device by default. Any optional AI request must clearly disclose what data is sent and obtain consent.

## Existing foundation verified

- Flutter application with Android and Web platform folders.
- Vedic chart and KP calculation capabilities documented by the upstream project.
- Bundled Jyotish calculation package and Swiss Ephemeris assets.
- Local SQLite-oriented data architecture and offline-first city lookup described in the project documentation.

## Delivery phases

### Phase 1 — Identity and platform baseline
- [x] Create dedicated `feature/jyotish-aura-branding` branch.
- [x] Set application title to Jyotish Aura in Flutter.
- [x] Update Android launcher label.
- [x] Update Web page title, metadata, PWA name and theme colors.
- [x] Rebrand the repository README and add Android build instructions.
- [ ] Replace launcher and web icons with approved Jyotish Aura artwork.
- [ ] Run Flutter formatting, static analysis and Android/Web release builds.

### Phase 2 — User experience
- [ ] Audit current routes and screens before changing navigation.
- [ ] Apply a consistent purple-and-gold design system.
- [ ] Build a responsive dashboard for Android phones, tablets and desktop browsers.
- [ ] Add clear first-run onboarding and birth-profile management.
- [ ] Provide accessible typography and localization infrastructure.

### Phase 3 — Astrology experience
- [ ] Connect existing chart calculations to a guided birth-chart flow.
- [ ] Present Kundali, divisional charts, Nakshatra, Dasha and KP results with explanations.
- [ ] Add daily Panchang and transit summaries.
- [ ] Add numerology views with transparent calculation methods.
- [ ] Label interpretive astrology content as cultural/spiritual guidance, not scientific certainty or guaranteed outcomes.

### Phase 4 — AI and language
- [ ] Design opt-in AI explanations that do not replace the calculation engine.
- [ ] Minimize personal birth data sent to external services; avoid sending it unless required and consented to.
- [ ] Add Hindi and Kannada translations, then Telugu after review.
- [ ] Include a non-AI/offline fallback for core chart features.

### Phase 5 — Membership and release
- [ ] Define free versus premium entitlements.
- [ ] Add secure server-side subscription validation before enabling paid access.
- [ ] Add privacy policy, terms, data export and account/data deletion flows if accounts are introduced.
- [ ] Add automated tests and CI builds for Android and Web.
- [ ] Produce signed Android release artifacts and deploy the Web build after testing.

## Release safeguards

- Preserve upstream GPL-3.0 license notices and comply with its source-distribution requirements for derivative releases.
- Never promise that astrology predicts health, financial, legal or other high-stakes outcomes.
- Do not launch payments until entitlement verification, refund handling and store compliance are implemented.
- Do not claim that an APK or hosted website is ready until a reproducible build and smoke test succeed.
