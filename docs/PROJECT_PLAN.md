# ColorZen — Project Plan

**Status**: Draft v2.0 — MVP-first pivot (2026-06-29). Step numbers below match [ROADMAP.md](ROADMAP.md)'s MVP fast-track; the original Phase 0-10 task breakdown is preserved below as "Post-MVP phase detail."

## MVP fast-track task breakdown

### Step 0 — Toolchain setup
- Install Flutter SDK (stable channel) and Android SDK command-line tools.
- `flutter doctor` clean (no blocking issues).
- Decide test target: a physical Android device over USB (fastest, no emulator setup) or an AVD emulator — see [INITIAL_IMPLEMENTATION_STRATEGY.md](INITIAL_IMPLEMENTATION_STRATEGY.md) §2.
- Create the Google Play Console developer account ($25 one-time) — needed eventually, can run in parallel with build work since Play's identity verification can take days.
- **Exit criteria**: a default `flutter create` app runs on the chosen device/emulator.

### Step 1 — App shell
- `flutter create colorzen_app`; add Riverpod (`riverpod_generator`), GoRouter, Material 3 theme (light/dark).
- Minimal `core/`, `config/`, `shared/` per [REPOSITORY_STRUCTURE.md](REPOSITORY_STRUCTURE.md) §2 (MVP subset only).
- Settings screen (dark mode toggle, basic accessibility options) — no auth screen, no account UI at all.
- **Exit criteria**: themed, navigable shell app.

### Step 2 — Coloring engine
- Implement `coloring_engine` feature: tiled `CustomPainter` renderer, region-buffer (`regions.png`) decoder, palette bar, zoom/pan controller — per [ARCHITECTURE.md](ARCHITECTURE.md) §5.
- Undo/redo command stack, magic-fill (region-adjacency lookup), hints.
- Local-only autosave (`drift`/`Isar` or even simpler key-value storage for v1's smaller data needs) — no sync, per [ARCHITECTURE.md](ARCHITECTURE.md) §6.
- Hand-author 1-2 test artworks in the region format to develop against before the pipeline (step 3) exists.
- Performance-test on a low-spec device/emulator profile.
- **Exit criteria**: one real artwork fully fillable, zoomable, undo/redo-able, autosaved, works fully offline.

### Step 3 — Content pipeline (one-time script, not a deployed service)
- Write the conversion pipeline locally (Pillow/OpenCV/NumPy/K-Means) per [API_SPEC.md](API_SPEC.md) §4: noise reduction → quantization (k = difficulty tier color count) → region detection/merge → numbering → export to `manifest.json`/`regions.png`/`region_index.json`.
- Batch-generate source images via a hosted AI image API (e.g. Flux Schnell, ~$0.003/image) — 150-300+ images for an initial catalog, total cost under a few dollars.
- Run every generated image through the conversion script; manually QA the output before publishing (reject degenerate/noisy results).
- Upload the resulting artwork folders + a top-level `manifest.json` (artwork list + categories) to a public Cloud Storage bucket (or bundle directly in app assets if simplest).
- **Exit criteria**: a real, reviewed catalog of 150+ artworks, hosted and reachable by the app.
- **Note**: this can be prototyped in parallel with Step 2 since it's a separate, independent script — no Flutter dependency.

### Step 4 — Content system
- Categories grid, search (keyword + difficulty filter), favorites, downloads-for-offline — all reading from the static manifest produced in Step 3 and writing favorites/downloads to local storage only.
- Completed-artwork local gallery (simple list, no social features).
- **Exit criteria**: full browse → select → color → favorite/download loop works against the real catalog.

### Step 5 — Ads integration
- AdMob SDK integration; interstitial at natural breaks (category exit, session end — never mid-canvas) and a rewarded-video slot for "+1 hint," per [MONETIZATION.md](MONETIZATION.md).
- Frequency cap configured (e.g. max 1 interstitial per 5 minutes of active use).
- **Exit criteria**: ads display correctly in a test build with AdMob test ad units, frequency cap verified.

### Step 6 — Hardening & store submission
- Low-end-device performance re-test (the actual gate, not just "it ran on my phone").
- Wire Crashlytics + Analytics (Firebase, no Auth needed for either).
- Accessibility pass (text scaling, colorblind palette mode, screen-reader labels).
- Write and publish a Privacy Policy; complete Google Play's "Data Safety" form honestly (AdMob + Analytics data collection must be disclosed even with no accounts).
- Store listing assets (icon, screenshots, short/long description), ASO keyword pass.
- Switch AdMob to production ad unit IDs; submit to Play Console internal testing track, then promote to production.
- **Exit criteria**: public release live on Google Play, real ads serving, real users able to install and play.

## Solo-founder notes (MVP track)

AI pair-programming accelerates almost all of the above (boilerplate, the conversion script, ad SDK wiring). The one place to slow down and review manually regardless: the coloring-engine renderer's actual on-device performance (step 2) and the Play Data Safety form (step 6) — a wrong answer there is a store-policy risk, not just a bug.

---

## Post-MVP phase detail (original full-spec plan, resumes after MVP launch)

Phase numbering matches the original [ROADMAP.md](ROADMAP.md) Post-MVP table. These are unchanged in substance from the original plan — only their *timing* moved, from "before any launch" to "after MVP launch, prioritized by real usage data."

### Phase 1 (remainder) — Accounts, Cloud Sync, CI/CD hardening
- Add Firebase Auth (email/password, Google, Apple, guest-mode linking), migrate local-only progress/favorites/downloads to sync with Firestore (`userProgress`, `favorites`, `downloads` per [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md)), formal CI/CD with Fastlane release lanes.
- **Dependencies**: MVP launched; this unlocks everything else Post-MVP (subscriptions, community, etc. all need identity).

### Phase 5 — Ads, Subscriptions, Premium, Billing
- Play Billing + Apple IAP, `verifyPurchase` + webhook handlers, premium feature-gating per [MONETIZATION.md](MONETIZATION.md).
- **Dependencies**: Phase 1 (remainder).

### Phase 6 — Gamification
- Daily rewards, achievements, XP/streaks (with streak-freeze), opt-in leaderboards.
- **Dependencies**: Phase 1 (remainder) for per-user state.

### Phase 7 — Community
- Profiles, posts/comments/likes, moderation pipeline, reports queue.
- **Dependencies**: Phase 1, Phase 6. Gate: founder explicitly recommits to ongoing moderation cadence before starting (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)).

### Phase 4 (productized) — Photo-to-coloring as a live feature
- Deploy the Step-3 conversion pipeline as a real Cloud Run service (`colorzen-ai-service`), expose `generateColoringFromPhoto` to users with rate limits per [SECURITY.md](SECURITY.md) §9.
- **Dependencies**: Phase 1 (remainder) for per-user quotas.

### Phase 8 — AI Generation (live, in-app)
- Prompt-to-coloring-page UI, credit system, double moderation pass.
- **Dependencies**: Phase 4 (productized), Phase 5 (to fund/cap cost).

### Phases 9-10 — Production hardening for scale, iOS/Web
- Revisit once Android MVP + Post-MVP core (accounts/billing) have proven the model and justify the investment in additional platforms.
