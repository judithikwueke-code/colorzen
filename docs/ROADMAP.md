# ColorZen — Roadmap

**Status**: Draft v2.0 — MVP-first pivot (2026-06-29)

> **Why this changed**: the original roadmap (preserved below as "Post-MVP roadmap") sequenced the entire feature spec — accounts, subscriptions, gamification, community, live AI generation — over ~11-14 solo-founder months before any public launch or revenue. The confirmed direction is the opposite: launch cheap and fast, start earning AdMob ad revenue immediately, and build the rest of the spec incrementally afterward, funded and informed by a live app instead of guessed up front. See [PRD.md](PRD.md) and [INITIAL_IMPLEMENTATION_STRATEGY.md](INITIAL_IMPLEMENTATION_STRATEGY.md) for what's actually in v1.

## MVP fast-track

Pacing assumption: solo founder, AI-assisted, ~15-25 effective hours/week. Durations are weeks from project start, estimates not commitments.

| Step | Scope | Target duration | Exit criteria |
|---|---|---|---|
| 0 | Toolchain setup | 1-3 days | Flutter/Android SDK installed, `flutter doctor` clean, a test device or emulator running |
| 1 | App shell | 3-5 days | Themed Flutter app, GoRouter nav, settings screen, dark mode — no auth screen at all |
| 2 | Coloring engine | 2-4 weeks | One hand-built test artwork fully fillable: zoom/pan, fill, undo/redo, autosave to local storage, offline by construction (longest step — see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #1) |
| 3 | Content pipeline (one-time) | 3-7 days, can overlap step 2 | Python script batch-generates 150-300+ artworks (hosted AI image-gen → CV conversion, see [API_SPEC.md](API_SPEC.md) §4) and the founder manually QAs the output |
| 4 | Content system | 1-2 weeks | Categories, search, favorites, downloads working against the static manifest produced in step 3 |
| 5 | Ads integration | 2-4 days | AdMob banner + interstitial live, capped frequency per [MONETIZATION.md](MONETIZATION.md) |
| 6 | Hardening & store submission | 1-2 weeks | Low-end-device perf pass, crash reporting wired (Crashlytics), Privacy Policy + Play Data Safety form, store listing assets, internal testing track → production |

**Total estimate: roughly 6-10 weeks** to a public Play Store launch generating ad revenue — versus ~11-14 months for the full original spec. The coloring engine (step 2) remains the long pole; everything cut from the original plan (accounts, billing, gamification, community, live AI features) was most of what made the old estimate so long.

## Milestones (MVP)

- **N1**: Toolchain ready, `flutter create` scaffold runs on a device/emulator.
- **N2**: First hand-built artwork fully fillable end-to-end, no backend.
- **N3**: Real bootstrap catalog (150-300+ pieces) generated and QA'd.
- **N4**: Ads live, full content browsing flow works against the real catalog.
- **N5**: Public launch on Google Play.

## Post-MVP roadmap (original full-spec sequencing, preserved for later)

These phases pick back up **after** N5, prioritized by what ad-revenue/usage data shows is actually worth building, not necessarily in this order:

| Phase | Name | Notes |
|---|---|---|
| 1 (remainder) | Accounts, cloud sync, CI/CD hardening | First Post-MVP phase — unlocks subscriptions and cross-device continuity |
| 5 | Subscriptions, Premium, Billing | High priority once there's traffic to convert |
| 6 | Gamification | Cuttable/reorderable based on retention data |
| 7 | Community | Standing moderation burden — reconfirm appetite before starting (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)) |
| 4 (productized) | Photo-to-coloring as a live feature | Reuses the step-3 pipeline, now exposed to users |
| 8 | AI Generation (live, in-app) | Highest differentiation potential per [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md), but also highest cost/safety risk — sequence after billing exists to fund it |
| 9-10 | Production hardening for scale, iOS/Web | Once Android MVP has proven the model |

Full task-level detail for both the MVP fast-track and the Post-MVP phases is in [PROJECT_PLAN.md](PROJECT_PLAN.md).
