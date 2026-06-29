# ColorZen — Product Requirements Document

**Status**: Draft v1.0 (Phase 0 — Planning)
**Owner**: Solo founder, AI-assisted
**Last updated**: 2026-06-29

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

Each feature is tagged with the implementation phase it belongs to (phase numbers and names are fixed across [ROADMAP.md](ROADMAP.md), [PROJECT_PLAN.md](PROJECT_PLAN.md), and [INITIAL_IMPLEMENTATION_STRATEGY.md](INITIAL_IMPLEMENTATION_STRATEGY.md)).

### Core / Account (Phase 1)
- Email/password, Google Sign-In, Apple Sign-In, anonymous Guest Mode with later account linking
- Home screen, dark mode, settings, accessibility options (text scaling, colorblind palette modes, screen-reader labels)

### Coloring Engine (Phase 2)
- Infinite zoom, smooth pan, touch-precise region fill
- Undo/redo, autosave, progress tracking, "magic fill" (smart same-color region fill), hints
- Offline-capable, optimized for low-end Android devices
- Cloud sync of progress across devices

### Content System (Phase 3)
- Categories, search, favorites, downloads for offline use, daily challenge
- Completed-artwork gallery

### Photo & AI Content Pipeline (Phase 4 build-out; Phase 8 for live in-app AI generation)
- Photo-to-coloring conversion (user uploads a photo → coloring page), difficulty tiers: Easy (10 colors), Medium (20 colors), Hard (40 colors), Expert (80 colors)
- AI-bootstrapped catalog (founder-run batch pipeline, pre-launch and ongoing) — primary content source strategy (confirmed with user)
- Prompt-based AI generation as a live in-app feature, credit-limited (Phase 8)

### Monetization (Phase 5)
- AdMob interstitial + rewarded ads (free tier)
- Subscriptions: Monthly, Yearly, Lifetime (see [MONETIZATION.md](MONETIZATION.md) for exact pricing)
- Premium: ad-free, unlimited hints, unlimited imports/downloads, exclusive categories, more AI generation credits, cloud backup

### Gamification (Phase 6)
- Daily rewards, achievements/badges, XP, streaks, optional leaderboards, seasonal events
- Default experience is **non-competitive**; leaderboards are opt-in, not forced

### Community (Phase 7)
- Public profiles, sharing completed art, collections, likes, comments, following
- Moderation queue, reporting, user-generated-content safeguards

### Family & Kids (cross-cutting, Phase 1 foundation + Phase 6/7 depth)
- Family Mode: parent account owns one or more child sub-profiles; parent can view child's completed gallery without exposing the child to public community features
- Kids Mode: no ads, no public profile/community, no AI prompt generation, simplified content, COPPA-aligned design (see [SECURITY.md](SECURITY.md))
- Educational content: light factual captions on selected categories (e.g., a planet artwork includes a one-line fact)
- Mindfulness Mode: ambient soundscape option, calm session-summary screen instead of score-driven summary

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
