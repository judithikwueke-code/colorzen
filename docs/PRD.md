# ColorZen — Product Requirements Document

**Status**: Draft v1.0 (Phase 0 — Planning)
**Owner**: Solo founder, AI-assisted
**Last updated**: 2026-06-29

> **MVP-first pivot (2026-06-29)**: Confirmed direction — launch fast and cheap, start earning AdMob ad revenue as soon as possible. v1 ships with the coloring engine, an AI-bootstrapped artwork catalog, and local-only categories/search/favorites — **no accounts, no subscriptions, no community/gamification/family-kids/mindfulness features, no live in-app AI generation**. Everything below is the full long-term vision; §5 tags each feature **[MVP]** or **[Post-MVP]** so it's clear what ships now vs. later. See [ROADMAP.md](ROADMAP.md) and [INITIAL_IMPLEMENTATION_STRATEGY.md](INITIAL_IMPLEMENTATION_STRATEGY.md) for the revised fast-launch sequencing.

## 1. Vision

ColorZen is a mobile-first, relaxation-focused Color-By-Number app. Users fill numbered regions of digital artwork with color to produce a finished picture, with progress saved across sessions and devices. ColorZen differentiates on three pillars: **original AI-bootstrapped content at scale**, **true offline-first design**, and **a calmer, less anxiety-inducing take on gamification** than typical genre entries.

One-line pitch: *"Color by number, your way — endless original art, AI-generated on demand, no pressure."*

## 2. Goals

- Ship a polished, performant Android app capable of supporting millions of users without backend or rendering redesign.
- Build an original, legally clean content catalog using an AI-generation-first pipeline rather than licensing or copying existing coloring-app art.
- Establish sustainable monetization (ads + subscriptions + lifetime tier) from day one of public launch.
- Support adults (relaxation/mindfulness), families (shared device, parent-supervised kids), and creative users (photo-to-coloring, prompt-based AI generation) as first-class personas, not afterthoughts.

### Non-goals (explicit)

- We will **not** copy any code, artwork, icons, branding, UI chrome, onboarding copy, or premium-package structure from Happy Color or any other reference app. Happy Color is a behavioral benchmark only (see [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md)).
- No desktop app in v1.
- No real-time multiplayer/collaborative coloring in v1.
- No user-content marketplace (selling/buying user-generated artwork) in v1.
- No web app until Phase 3 of the platform rollout (post Android + iOS).

## 3. Target personas

| Persona | Need | Primary features used |
|---|---|---|
| **Relaxation Rae** — adult, uses app to unwind in the evening | Calm, low-pressure session; no jarring ads mid-session | Mindfulness Mode, offline downloads, ad-light free tier |
| **Completionist Cole** — adult, motivated by progress/collection | Sense of achievement, structured goals | Achievements, streaks, daily challenges, favorites/completed gallery |
| **Parent Priya** — sets up the app for her 7-year-old | Safe, ad-free, simple experience for her child; visibility into child's activity | Family Mode, Kids Mode, parent-owned account with child sub-profile |
| **Creative Chris** — wants personalized content | Turn own photos or ideas into coloring pages | Photo-to-coloring conversion, AI prompt generation |

## 4. Platform strategy

**Android → iOS → Web**, in that order.

Rationale: Android gives the largest, most fragmented device/performance test surface early (forces good low-end-device engineering before iOS, where hardware variance is much smaller), has faster store review iteration for a solo founder, and Google Play's staged rollout/internal testing tracks are well suited to incremental, AI-assisted solo development.

**Assumption/caveat**: Flutter Web has real limitations for canvas-heavy, large-asset apps (bundle size, rendering throughput). The Web phase scope may need to be reduced (e.g., browsing/account management only, coloring canvas deferred) — to be revisited when Web phase planning begins, not now.

## 5. Feature list by theme

Each feature is tagged **[MVP]** (ships in the fast-launch v1) or **[Post-MVP]** (deferred until after launch, once the app is live and earning). Phase numbers in parentheses refer to the original full-build sequencing in [ROADMAP.md](ROADMAP.md)/[PROJECT_PLAN.md](PROJECT_PLAN.md) for when each Post-MVP item gets picked back up.

### Core / Account
- **[Post-MVP]** Email/password, Google Sign-In, Apple Sign-In, account linking — v1 ships with no accounts at all
- **[MVP]** Home screen, dark mode, settings, accessibility options (text scaling, colorblind palette modes, screen-reader labels)
- **[MVP]** Anonymous local app state only — no sign-in screen in v1

### Coloring Engine
- **[MVP]** Infinite zoom, smooth pan, touch-precise region fill
- **[MVP]** Undo/redo, autosave (to local device storage), progress tracking, "magic fill", hints
- **[MVP]** Offline-capable, optimized for low-end Android devices
- **[Post-MVP]** Cloud sync of progress across devices (Phase 1/2 revisit, once accounts exist)

### Content System
- **[MVP]** Categories, search, favorites, downloads for offline use — all backed by local storage, not a user account
- **[Post-MVP]** Full daily-challenge mechanic with bonus XP (a simple "recently completed" local list ships in MVP; XP doesn't exist yet)

### Content Pipeline
- **[MVP]** AI-bootstrapped catalog — run once by the founder as an offline batch job (hosted image-gen API → CV conversion script) to produce the initial artwork set; **not** a live in-app feature (Phase 4)
- **[Post-MVP]** Photo-to-coloring conversion as a user-facing in-app feature (Phase 4 productization)
- **[Post-MVP]** Prompt-based AI generation as a live in-app feature, credit-limited (Phase 8)

### Monetization
- **[MVP]** AdMob interstitial + banner/rewarded ads — the entire v1 revenue model
- **[Post-MVP]** Subscriptions: Monthly, Yearly, Lifetime (Phase 5) — see [MONETIZATION.md](MONETIZATION.md)
- **[Post-MVP]** Premium feature gating (unlimited hints/downloads, exclusive categories, cloud backup) — meaningless without accounts/subscriptions existing yet

### Gamification — **[Post-MVP]** (Phase 6)
- Daily rewards, achievements/badges, XP, streaks, optional leaderboards, seasonal events

### Community — **[Post-MVP]** (Phase 7)
- Public profiles, sharing, collections, likes, comments, following, moderation queue

### Family & Kids, Mindfulness, Educational — **[Post-MVP]** (cross-cutting, Phase 6/7 depth)
- Family Mode, Kids Mode, educational captions, Mindfulness Mode — all deferred. v1's single anonymous experience collects no personal data and has no targeted-ad/account exposure for minors, but it is not a *designed* kids product yet.

## 6. Success metrics / KPIs

These are illustrative v1 targets, not commitments — to be revisited once real usage data exists.

- D1 retention ≥ 30%, D7 ≥ 12%, D30 ≥ 5% (typical casual-game/relaxation-app benchmarks)
- Free-to-paid conversion ≥ 2-4% within first 90 days of a cohort
- Crash-free sessions ≥ 99.5%
- AI generation cost per DAU stays within the monthly budget ceiling set in [MONETIZATION.md](MONETIZATION.md) / [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)
- App store rating ≥ 4.3 stars sustained post-launch

## 7. Out of scope for v1

- Desktop app, real-time multiplayer coloring, UGC marketplace, web coloring canvas (browsing-only Web may ship later), third-party social network integrations beyond native share sheets, NFT/blockchain anything.

## 8. Assumptions & open items log

Documented per the user's standing instruction to make reasonable assumptions, log them, and continue rather than blocking on every open question. These are flagged for the user's review before or during Phase 1, not blocking Phase 0 documentation:

| Item | Current assumption | Why it's open |
|---|---|---|
| App name availability | Proceeding with "ColorZen" | No trademark/Play Store/App Store name-collision search has been run yet — recommend doing this before investing in branding assets |
| AI generation budget ceiling | Assume ~$50/month for pre-launch bootstrap batch generation, revisit for live in-app usage once Phase 8 is scoped | No explicit dollar ceiling has been set by the founder yet |
| Firestore data residency | Assume `nam5` (US multi-region) default, revisit if EU/UK user base proves significant given GDPR/UK GDPR data-residency preferences | Founder's target market geography not yet specified |
| Flutter Web feasibility | Assume reduced-scope Web app (no canvas) until proven otherwise | Flutter Web canvas performance for large coloring images is unverified |
| Community moderation operations | Assume founder personally moderates reports until volume requires tooling/help | Community (Phase 7) is a standing operational cost, not just a build task |

## 9. Glossary

- **Region**: a contiguous, pre-computed area of an artwork sharing one palette color and one number.
- **Palette**: the ordered list of colors used in an artwork, each mapped to a number.
- **Magic fill**: an assist feature that fills a region (or all regions sharing a color) in one tap instead of manual scrubbing.
- **Difficulty tier**: Easy (10 colors), Medium (20 colors), Hard (40 colors), Expert (80 colors) — fixed across the product, see [ARCHITECTURE.md](ARCHITECTURE.md) and [API_SPEC.md](API_SPEC.md).
- **Bootstrap catalog**: the initial AI-generated artwork library created via an offline batch pipeline before/around launch, distinct from live in-app AI generation.
