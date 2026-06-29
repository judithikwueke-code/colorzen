# ColorZen — Architecture

**Status**: Draft v1.0 (Phase 0 — Planning)

> **MVP v1 note**: v1 has **no Firebase Auth and no Firestore backend**. Progress/favorites/downloads live in local on-device storage only (see §6). Artwork content is served from a simple static manifest (Cloud Storage or even bundled app assets), not a live database. The Clean Architecture/feature-first structure and the coloring-engine design below still apply in full — the Data layer just talks to local storage and a static manifest fetch instead of Firestore for now; swapping in the full backend later (Post-MVP) is a Data-layer-only change given the Domain layer never depends on Firebase directly (§1).

## 1. Architecture style: Clean Architecture

```
        ┌────────────────────┐
        │   Presentation     │  Widgets, screens, Riverpod Notifiers/Consumers
        └─────────▲──────────┘
                   │ depends on
        ┌─────────┴──────────┐
        │      Domain        │  Entities, use cases, repository interfaces
        │  (no Flutter/      │  — pure Dart, zero framework imports
        │   Firebase imports)│
        └─────────▲──────────┘
                   │ implements
        ┌─────────┴──────────┐
        │       Data         │  Repository implementations, DTOs, mappers
        └─────────▲──────────┘
                   │ talks to
        ┌─────────┴──────────┐
        │   Infrastructure   │  Firebase SDK, local DB (drift/Isar), HTTP clients
        └────────────────────┘
```

Dependency rule: arrows point **inward**. Domain never imports Flutter, Firebase, or any infrastructure package — it defines interfaces (`ArtworkRepository`, `ProgressRepository`, etc.) that Data implements. This keeps business logic (e.g., "is this region eligible for magic fill") unit-testable without spinning up Firebase emulators, and means swapping infrastructure (e.g., Firestore for another DB later) only touches the Data layer.

## 2. Feature-first module structure

`lib/` is organized **feature-first**, not layer-first: each feature folder (`coloring_engine/`, `auth/`, `community/`, etc.) contains its own `presentation/domain/data/providers/widgets/models/test/` subtree. Rationale: a solo founder (or any small team) works on one feature end-to-end at a time; feature-first keeps all the files for "today's task" co-located instead of scattered across `lib/presentation/`, `lib/domain/`, etc. Shared code that multiple features need lives in `core/` and `shared/`. Full tree in [REPOSITORY_STRUCTURE.md](REPOSITORY_STRUCTURE.md).

## 3. State management & DI

**Riverpod 2.x with code generation** (`riverpod_generator`/`@riverpod`), not the legacy `Provider` package. Each feature exposes:
- Repository providers (Data layer, e.g. `artworkRepositoryProvider`)
- Notifier/AsyncNotifier providers for use-case orchestration (Domain/Presentation boundary, e.g. `coloringSessionNotifierProvider`)
- Riverpod **is** the dependency-injection mechanism — no separate service locator needed.

## 4. Routing

**GoRouter**, typed routes, with route guards:
- Auth guard — redirect to sign-in/guest-provisioning if no session
- Premium guard — redirect to paywall sheet on premium-locked routes
- Kids-mode guard — blocks navigation into community/AI-generation routes when the active profile is a child sub-profile

## 5. Coloring engine deep-dive (highest-risk subsystem)

### 5.1 Deviation from the original brief

The originally specified data format was a flat JSON array of per-pixel palette indices:
```json
{"width":1000,"height":1000,"palette":["#FF0000","#00FF00","#0000FF"],"pixels":[[1,2,3],[2,1,3]]}
```
This does not scale: a 1000×1000 image is 1,000,000 integers — even packed at 1 byte/pixel that is ~1MB *uncompressed per artwork*, multiplied across a catalog of thousands. It also gives no efficient way to do "magic fill" (flood-fill at runtime over a million-element array) or hit-testing on tap without rasterizing the whole buffer every time.

**ColorZen's region-based format** (generated once by the Python pipeline, see [API_SPEC.md](API_SPEC.md), consumed read-only by Flutter) preserves all the same conceptual information (width, height, palette, per-pixel color assignment) but restructures it for runtime performance:

```
artworks/{artworkId}/
  manifest.json        // { width, height, regionCount, palette: [{id, hex, colorNumber}], difficulty }
  regions.png           // 16-bit grayscale PNG; each pixel value = region ID. PNG gives free compression
                         // and hardware-accelerated decode via dart:ui — no custom binary codec to maintain.
  region_index.json     // { regionId: { colorId, boundingBox, centroid, pixelCount } }
  thumbnail.webp
  preview.webp
```

Key properties:
- Region ID (geometry, immutable) is decoupled from color assignment (palette, can change — supports re-coloring/hint logic without touching geometry).
- Magic fill is a pre-computed region-adjacency lookup, O(affected regions) instead of O(image pixels) at runtime.
- Target size budget per artwork (validated during Phase 4 with real benchmark images): under ~150KB region buffer + ~30KB manifest at Medium difficulty (20 colors).

### 5.2 Rendering strategy (low-end Android target)

- Canvas is tiled into fixed logical chunks (e.g. 256×256 px) using `CustomPainter` + `PictureRecorder` caching — only the tile(s) intersecting an active fill operation are re-rasterized.
- Decoded region-buffer images use `cacheWidth`/`cacheHeight` to cap memory regardless of source resolution.
- "Infinite zoom" is implemented as progressive re-rasterization at higher tile resolution as zoom level increases, not a single fixed-resolution bitmap stretched.

### 5.3 Undo/redo

Implemented as a command stack (`FillRegionCommand`, `UndoCommand`) at the Domain layer — each fill action is a discrete, reversible command, unbounded within a session (improvement over typical limited-depth undo stacks in genre apps).

### 5.4 Progress saving format

Progress is a small sparse delta, **not** a re-save of pixel/region data:
```json
{ "artworkId": "...", "filledRegionIds": [12, 45, 46], "lastColorUsed": 3, "percentComplete": 0.34, "updatedAt": "2026-06-29T10:00:00Z" }
```
This is what syncs to Firestore's `userProgress` subcollection (see [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md)) and is the basis for offline-first conflict resolution.

### 5.5 Autosave

Debounced autosave triggers: on region-complete (after a short idle debounce), on app-background, and on explicit session-end. Local-first write (instant), background sync to Firestore.

## 6. Offline-first & sync strategy

**[MVP v1]**: there is no remote sync at all — `drift`/`Isar` local storage *is* the only datastore for progress/favorites/downloads in v1, full stop, since there are no accounts to sync across devices. The design below is the **Post-MVP** target once accounts ship.

- Local cache mirrors the relevant Firestore subset using `drift` (SQLite) or `Isar` for structured local data (progress, favorites, downloaded-artwork manifests); binary artwork assets cached directly as files.
- Sync queue: writes happen locally first, then enqueue for background sync. Conflict resolution is **last-write-wins by `updatedAt`** at the progress-delta level — the conflict surface is small because deltas are append-only "filled region" sets rather than full-document overwrites, so even a same-artwork edit on two devices mostly merges (union of filled regions) rather than truly conflicting. Explicit test case required: artwork completed offline on device A, opened later on device B before sync completes.

## 7. Error handling

Standard `Result`/`Either`-style return type (via `fpdart` or a small hand-rolled `Either<Failure, T>`) at Domain/Data boundaries instead of throwing across layers — keeps Presentation code able to pattern-match on success/failure without try/catch sprawl.

## 8. Cross-cutting concerns

- **Analytics/Crashlytics/Cloud Messaging**: wired at the Infrastructure layer, invoked through small abstracted service interfaces in `services/` (e.g. `AnalyticsService`) so Domain/Presentation never import the Firebase SDK directly — supports future provider swaps and easier testing.
- **Remote Config**: used for feature flags and kill switches (e.g., disable AI generation entirely if cost spikes — see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)), read through a typed config-keys abstraction in `config/remote_config_keys.dart`.

## 9. Scalability notes (millions of users)

- Artwork binary assets served from Cloud Storage behind a CDN, never read repeatedly from Firestore.
- Firestore composite indexes defined upfront for known query patterns (see [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) §3).
- Cloud Functions on hot paths (purchase verification, daily challenge rotation) configured with minimum instances to mitigate cold-start latency.
- Denormalized counters (likes, completion popularity) updated via Cloud Functions triggers only — never incremented directly by client writes, preventing both race conditions and client-side cheating at scale.

## 10. Two-repository split

`colorzen-app` (Flutter) and `colorzen-ai-service` (Python/FastAPI) are separate repositories with independent CI/CD and deploy targets (mobile app store vs. Cloud Run). Full structure in [REPOSITORY_STRUCTURE.md](REPOSITORY_STRUCTURE.md); contract between them defined in [API_SPEC.md](API_SPEC.md).
