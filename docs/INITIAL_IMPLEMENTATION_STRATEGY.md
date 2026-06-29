# ColorZen — Initial Implementation Strategy

**Status**: Draft v2.0 — MVP-first pivot (2026-06-29). This is the narrow, tactical "what do I actually type first" extract of [PROJECT_PLAN.md](PROJECT_PLAN.md)'s MVP fast-track, Steps 0-2.

## 1. Definition of "ready to start coding"

The 12-document planning package is approved (it is). No further doc revision is required before Step 0 — this document supersedes the original full-spec version for sequencing purposes; the rest of the planning set remains valid as the Post-MVP target architecture.

## 2. Toolchain setup (Step 0)

Confirmed on this machine: Java 17 present (good — satisfies Android Gradle requirements), but **Flutter, Dart, ADB, and Firebase CLI are not installed**. Setup needed:

1. Install the Flutter SDK (stable channel) for Windows.
2. Install Android SDK command-line tools (`sdkmanager`, `platform-tools`, a build-tools version, a platform image) — full Android Studio is optional; the command-line tools alone are enough to build and deploy.
3. Accept Android SDK licenses (`flutter doctor --android-licenses`).
4. Add `flutter`/`dart`/`adb` to PATH.
5. **Decide the test target**: a physical Android phone connected via USB with Developer Mode + USB debugging enabled (fastest path — no emulator setup, no virtualization/hardware-acceleration concerns) vs. an Android Virtual Device emulator (more setup, needs more disk space and CPU virtualization support, but doesn't require a spare phone). This choice should be made before installing the Android SDK so the right components are pulled.
6. `flutter doctor` should report no blocking issues once the above is done.

## 3. Build order rationale

**App shell → coloring engine**, full stop — there is no auth step in this version, since v1 has no accounts (see [PRD.md](PRD.md) MVP pivot note). The app shell (theme, navigation, settings) exists mainly to have somewhere to mount the coloring-engine screen and to validate the Flutter toolchain is working before tackling the hardest part of the app.

## 4. First vertical slice (target milestone)

One **hand-authored** test artwork, rendered with the real region-format renderer (per [ARCHITECTURE.md](ARCHITECTURE.md) §5.1) — tiled `CustomPainter`, region-buffer PNG decode, palette bar — genuinely fillable by tapping regions, with working undo/redo. **No persistence required yet** for this first slice; the goal is purely to prove the rendering/fill mechanic works and performs acceptably on the chosen test device before adding storage or real content.

## 5. Second vertical slice

Same artwork, now with progress **autosaved to local on-device storage** (no Firestore, no accounts — just local persistence so progress survives an app restart). This proves the full local save/restore loop before moving on to undo/redo depth, magic fill, and hints.

## 6. Then: the content pipeline, in parallel

Once the renderer/fill mechanic is proven (slices 1-2), start the content pipeline script (Step 3 in [PROJECT_PLAN.md](PROJECT_PLAN.md)) — it's an independent Python script with no Flutter dependency, so it can be built and run while the Flutter coloring-engine work (undo/redo polish, magic fill, hints, performance tuning) continues in parallel. The two threads converge at Step 4 (Content System), once there's both a working renderer and a real catalog to point it at.

## 7. Explicitly not yet

During Steps 0-4, do **not** start: accounts, cloud sync, subscriptions/billing, gamification, community, live in-app AI generation/photo-conversion, family/kids mode. These are real, valuable features — they're just sequenced **after** the MVP launches and starts earning, per [ROADMAP.md](ROADMAP.md)'s Post-MVP roadmap, not before.

## 8. Hand-off

Once Steps 0-2 are done (app shell + working coloring engine on a real artwork), proceed to [PROJECT_PLAN.md](PROJECT_PLAN.md) Steps 3-6 (content pipeline, content system, ads, hardening/submission) to reach public launch.
