# ColorZen — Initial Implementation Strategy

**Status**: Draft v1.0 (Phase 0 — Planning). This is the narrow, tactical "what do I actually type first" extract of [PROJECT_PLAN.md](PROJECT_PLAN.md)'s Phase 1 → early Phase 2.

## 1. Definition of "done with Phase 0"

All 12 documents in this package (PRD, REFERENCE_ANALYSIS, ARCHITECTURE, DATABASE_SCHEMA, API_SPEC, SECURITY, MONETIZATION, REPOSITORY_STRUCTURE, TECHNICAL_RISKS, ROADMAP, PROJECT_PLAN, and this document) reviewed and approved by the founder. No code is written before that approval, per the founder's standing instruction.

## 2. Day-one setup checklist (Phase 1 start)

1. Create `colorzen-app` and `colorzen-ai-service` GitHub repositories.
2. Create three Firebase projects: `colorzen-dev`, `colorzen-staging`, `colorzen-prod`.
3. `flutter create colorzen_app`; commit the bare scaffold.
4. Add Riverpod (`riverpod_generator`), GoRouter, Freezed, `json_serializable`, `flutter_hooks`, `responsive_framework` to `pubspec.yaml`.
5. Add `flutter-ci.yml` GitHub Actions workflow (lint + test + build on PR) before the first feature PR, not after.
6. Set branch protection on `main` (require CI pass + review) for both repos.
7. Scaffold Fastlane lanes (not yet used until Phase 9/10, but configured now so release tooling isn't a last-minute scramble).

## 3. Build-order rationale (Phase 1 → early Phase 2)

**Auth → navigation shell → theming → first coloring screen.** Rationale: you need a logged-in (or guest) user identity before almost anything else is meaningfully testable end-to-end (sync, favorites, even local progress benefits from having a stable uid to key local cache on) — building the coloring canvas against an undefined user context risks rework once auth lands. Theming comes after the navigation shell exists since it's applied to real screens, not built in isolation.

## 4. First vertical slice (target milestone, within Phase 2)

One **hardcoded** artwork, rendered with the **real** region-format renderer (per [ARCHITECTURE.md](ARCHITECTURE.md) §5.1) — tiled `CustomPainter`, region-buffer PNG decode, palette bar — and genuinely fillable by tapping regions. **No persistence yet** (no Firestore, no local DB) — this slice exists purely to prove the rendering/fill mechanic works and performs acceptably before any backend complexity is introduced. The test artwork itself can be hand-built (a small manually-authored `manifest.json`/`regions.png`/`region_index.json` triple) since the Python pipeline (Phase 4) doesn't exist yet.

## 5. Second vertical slice

Same artwork, now with progress **persisted to Firestore** for a real authed (or guest) user, plus the local offline cache wired in (per [ARCHITECTURE.md](ARCHITECTURE.md) §6) — proves the full progress-delta save/sync loop (`userProgress/{uid}/artworks/{artworkId}`, see [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md)) before moving on to building out the rest of the coloring engine (undo/redo, magic fill, hints) on top of a confirmed-working foundation.

## 6. Explicitly not yet

During this Phase 1 → early Phase 2 window, do **not** start: gamification, community, AI generation, or billing — even though these appear early in some feature lists, they are deliberately sequenced later per [ROADMAP.md](ROADMAP.md)/[PROJECT_PLAN.md](PROJECT_PLAN.md) (Phases 5-8). Building them before the coloring engine foundation is proven risks rework if the region-format/rendering approach needs adjustment.

## 7. Hand-off

Once both vertical slices above are working, proceed directly into [PROJECT_PLAN.md](PROJECT_PLAN.md)'s Phase 2 task list (undo/redo, magic fill, hints, full offline support, low-end-device perf testing) to complete the Coloring Engine phase.
