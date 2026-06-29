# ColorZen — Project Plan

**Status**: Draft v1.0 (Phase 0 — Planning). Phase names/numbers below are identical to [ROADMAP.md](ROADMAP.md) and [INITIAL_IMPLEMENTATION_STRATEGY.md](INITIAL_IMPLEMENTATION_STRATEGY.md).

## Phase 0 — Planning

- **Goal**: produce and approve the 12-document planning package.
- **Entry criteria**: none (project start).
- **Tasks**: write PRD/REFERENCE_ANALYSIS/ARCHITECTURE/DATABASE_SCHEMA/API_SPEC/SECURITY/MONETIZATION/REPOSITORY_STRUCTURE/TECHNICAL_RISKS/ROADMAP/PROJECT_PLAN/INITIAL_IMPLEMENTATION_STRATEGY; run a cross-document consistency pass.
- **Exit criteria**: founder reviews and approves all 12 docs.
- **Dependencies**: none.
- **Solo-founder notes**: this is the one phase where AI-assisted drafting (this whole package) materially accelerates a solo founder — but founder review/sign-off is still required before Phase 1 starts, per the founder's own standing instruction.

## Phase 1 — Flutter Setup, Navigation, Theme, Authentication, CI/CD

- **Goal**: a themed, navigable app shell with working auth and CI.
- **Entry criteria**: Phase 0 approved.
- **Tasks**:
  - Create `colorzen-app` and `colorzen-ai-service` GitHub repos; branch protection on `main`.
  - Create 3 Firebase projects (`colorzen-dev`, `colorzen-staging`, `colorzen-prod`).
  - `flutter create` scaffold; wire Riverpod + GoRouter boilerplate; Material 3 theme (light/dark).
  - Implement email/password, Google Sign-In, Apple Sign-In, and anonymous Guest Mode auth flows + guest-to-permanent linking (see [SECURITY.md](SECURITY.md) §1).
  - Stand up `core/`, `config/`, `services/`, `shared/` per [REPOSITORY_STRUCTURE.md](REPOSITORY_STRUCTURE.md) §2.
  - GitHub Actions: `flutter-ci.yml` (lint + test + build on PR).
  - Fastlane lanes scaffolded for internal-track upload (used starting Phase 9/10).
- **Exit criteria**: an authed (or guest) user can navigate a themed shell app; CI green on PRs.
- **Dependencies**: none beyond Phase 0.
- **Solo-founder notes**: AI pair-programming accelerates boilerplate (project scaffold, routing, theming); Firestore/Storage security rules (even minimal v1 versions) should always be manually reviewed line-by-line, never blind-trusted from generated code.

## Phase 2 — Coloring Engine

- **Goal**: the core gameplay loop works, performantly, offline.
- **Entry criteria**: Phase 1 exit criteria met.
- **Tasks**:
  - Implement `coloring_engine` feature per [ARCHITECTURE.md](ARCHITECTURE.md) §5: tiled `CustomPainter` renderer, region-buffer (`regions.png`) decoder, palette bar, zoom controller.
  - Implement undo/redo command stack, magic-fill (region-adjacency lookup), hints.
  - Implement local cache (`drift`/`Isar`) and the progress-delta autosave/sync flow (see [ARCHITECTURE.md](ARCHITECTURE.md) §5.4, §6).
  - Hand-author 1-3 test artworks in the region format (manually, before the Phase 4 pipeline exists) to develop/test against.
  - Performance-test on a low-spec Android device/emulator profile (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #1).
- **Exit criteria**: one real artwork fully fillable, zoomable, undo/redo-able, autosaved, works offline.
- **Dependencies**: Phase 1 (auth needed to test sync, even though local-only mode should work without it).
- **Solo-founder notes**: hardest phase technically — budget the most buffer here; do not let AI-generated rendering code skip the low-end-device perf test gate.

## Phase 3 — Content System

- **Goal**: real content discovery against real backend data.
- **Entry criteria**: Phase 2 exit criteria met.
- **Tasks**: categories grid, search (keyword + difficulty filter per [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md) #4), favorites, downloads/offline cache, daily challenge UI tied to `dailyChallengeRotation` (see [API_SPEC.md](API_SPEC.md) §3), completed-artwork gallery.
- **Exit criteria**: categories/search/favorites/downloads/daily content all working against real Firestore data and composite indexes from [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) §3.
- **Dependencies**: Phase 2 (renders artworks), Phase 1 (auth-scoped favorites/downloads).
- **Solo-founder notes**: good phase to parallelize with early Phase 4 prototyping since they touch different codebases.

## Phase 4 — Photo Conversion Engine

- **Goal**: the Python CV pipeline works end-to-end and bootstraps the launch catalog.
- **Entry criteria**: Phase 3 in progress or complete (not strictly blocking — see overlap chart below).
- **Tasks**:
  - Build `colorzen-ai-service` per [REPOSITORY_STRUCTURE.md](REPOSITORY_STRUCTURE.md) §3: preprocessing → K-Means quantization → region detection/merge → numbering → exporter.
  - Implement `/v1/convert-photo`, `/v1/jobs/{jobId}` endpoints; deploy to Cloud Run.
  - Integrate `generateColoringFromPhoto` Cloud Function calling the service (see [API_SPEC.md](API_SPEC.md) §3).
  - Run the AI-generation-first bootstrap batch (Replicate Flux/SDXL → conversion pipeline) to build the initial launch catalog (see [ARCHITECTURE.md](ARCHITECTURE.md) AI decision, [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #3).
  - Manual QA pass on the first batch of generated artworks before publishing.
- **Exit criteria**: a real user photo converts end-to-end into a fillable coloring page at all 4 difficulty tiers; bootstrap catalog reaches a meaningful initial size.
- **Dependencies**: Phase 2 (the output format must match the renderer); independent codebase from Flutter work, so CV prototyping can start in parallel with Phase 2/3.
- **Solo-founder notes**: second-hardest phase; the region-format contract with Phase 2 is the main integration risk — validate it early with a hand-converted test image before building the full pipeline.

## Phase 5 — Ads, Subscriptions, Premium Features, Billing

- **Goal**: real monetization live.
- **Entry criteria**: Phase 1 (auth) and Phase 3 (content gating) exit criteria met.
- **Tasks**: AdMob SDK integration with placement rules from [MONETIZATION.md](MONETIZATION.md) §5; Play Billing + Apple IAP integration; `verifyPurchase` Cloud Function + RTDN/App Store Server Notification webhooks (see [API_SPEC.md](API_SPEC.md) §5); premium feature-gating per [MONETIZATION.md](MONETIZATION.md) §3 feature matrix; paywall UI with Remote-Config-backed trigger parameters.
- **Exit criteria**: real test purchases verified server-side; ads live with capped frequency; premium gating enforced both client- and rules-side.
- **Dependencies**: Phase 1, Phase 3.
- **Solo-founder notes**: billing/receipt-verification logic should be manually reviewed, not just AI-generated and trusted — this is real-money logic.

## Phase 6 — Gamification

- **Goal**: retention mechanics live, non-competitive by default.
- **Entry criteria**: Phase 2/3 exit criteria met.
- **Tasks**: daily rewards, achievements/badges catalog + unlock logic (`onArtworkCompleted` trigger, see [API_SPEC.md](API_SPEC.md) §3), XP/streaks (with streak-freeze grace), opt-in leaderboards, seasonal events scaffolding.
- **Exit criteria**: achievements/streaks/XP working end-to-end; leaderboards opt-in and off by default.
- **Dependencies**: Phase 2/3 (needs completable content to react to).
- **Solo-founder notes**: most cuttable/deferrable phase under time pressure (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #5) — fine to ship a thinner v1 (achievements + streaks only, defer seasonal events).

## Phase 7 — Community

- **Goal**: sharing/social features live with a real moderation process behind them.
- **Entry criteria**: Phase 1 (auth/profiles), Phase 6 (XP/profile depth) ideally complete.
- **Tasks**: public profiles, post/comment/like flows, `onCommunityPostCreated` moderation trigger, `reportContent` + reports review queue (see [SECURITY.md](SECURITY.md) §8), founder-operated moderation runbook.
- **Exit criteria**: profiles/sharing/moderation queue live, **and** founder has explicitly committed to an ongoing moderation cadence (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md), Ongoing Operational Risk) before this phase is considered "done," not just "shipped."
- **Dependencies**: Phase 1, Phase 6.
- **Solo-founder notes**: second most cuttable/deferrable phase; consider shipping a read-only "share to external social" flow first and deferring in-app community (posts/comments/likes) if bandwidth is tight.

## Phase 8 — AI Generation

- **Goal**: the headline differentiator (prompt-to-coloring-page) ships safely.
- **Entry criteria**: Phase 4 (pipeline exists), Phase 5 (credit/billing system exists).
- **Tasks**: `ai_generation` feature UI (prompt input, credit display, job-status polling), `generateColoringFromPrompt` + `/v1/generate-from-prompt` integration, double moderation pass wiring (see [SECURITY.md](SECURITY.md) §10), Remote Config AI kill switch.
- **Exit criteria**: in-app prompt generation live, credit-capped, moderated end-to-end.
- **Dependencies**: Phase 4, Phase 5.
- **Solo-founder notes**: do not skip the output-moderation step even under time pressure — this is the single highest store-policy/legal-risk feature in the product.

## Phase 9 — Production Hardening

- **Goal**: the app is launch-ready from a quality/compliance standpoint.
- **Entry criteria**: Phases 1-8 functionally complete (Gamification/Community may be intentionally thin per their notes above).
- **Tasks**: performance pass (low-end device re-test), security review (rules audit, dependency audit), accessibility pass (text scaling, colorblind mode, screen reader labels per [PRD.md](PRD.md) §5), Crashlytics/Analytics verification, store-policy compliance checklist (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #7).
- **Exit criteria**: crash-free-session target met; accessibility checklist passed; compliance checklist passed.
- **Dependencies**: all prior build phases.
- **Solo-founder notes**: budget real time here — this phase is where AI-assisted speed in earlier phases tends to surface deferred quality debt.

## Phase 10 — Launch

- **Goal**: public launch.
- **Entry criteria**: Phase 9 exit criteria met.
- **Tasks**: store listing assets, ASO keyword research, privacy policy/terms publication (see the user's broader DOCUMENTATION REQUIREMENTS list — TERMS.md/PRIVACY_POLICY.md etc. are a separate, later documentation pass, not part of this Phase 0 package), Fastlane production release lanes, marketing plan execution.
- **Exit criteria**: public release live on Google Play.
- **Dependencies**: Phase 9.
- **Solo-founder notes**: iOS/Web phases (see [PRD.md](PRD.md) §4, [ROADMAP.md](ROADMAP.md)) are planned in detail only after this milestone.

## Cross-phase overlap chart (text Gantt)

```
Phase 0  [===]
Phase 1     [====]
Phase 2        [=======]
Phase 3              [====]
Phase 4           [========]   <- starts overlapping Phase 2/3 (separate codebase)
Phase 5                    [====]
Phase 6                       [=====]
Phase 7                            [======]
Phase 8                       [======]      <- depends on Phase 4 + 5, can overlap Phase 6/7
Phase 9                                   [====]
Phase 10                                      [===]
```
The only deliberate parallelization recommended for a solo founder: prototype the Python CV pipeline (Phase 4) while Flutter Phase 2/3 work is ongoing, since they're independent codebases with a fixed contract ([API_SPEC.md](API_SPEC.md)). Everything else is sequential by default — true parallel execution of unrelated Flutter feature phases is not recommended for one person, even AI-assisted, due to context-switching cost (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #5).
