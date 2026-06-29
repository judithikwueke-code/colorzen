# ColorZen — Repository Structure

**Status**: Draft v1.0 (Phase 0 — Planning)

> **MVP v1 note**: v1 only needs the `colorzen-app` repo. `colorzen-ai-service` isn't deployed at all for launch — the AI-bootstrap conversion pipeline (§3 below) runs as a one-off local script the founder runs manually, not a hosted service. Within `colorzen-app/lib/features/`, v1 only builds `coloring_engine`, `home`, `categories`, `search`, `favorites`, `downloads`, `settings` — every other feature folder listed in §2 is added later, one at a time, as each Post-MVP feature ships.

## 1. Two-repository decision

`colorzen-app` (Flutter) and `colorzen-ai-service` (Python) are **separate repositories**: different languages, different dependency ecosystems, different deploy targets (app stores vs. Cloud Run), and different CI pipelines. Keeping them separate avoids a monorepo's cross-language tooling overhead for a solo founder, at the cost of needing to keep [API_SPEC.md](API_SPEC.md) as the explicit, versioned contract between them.

## 2. `colorzen-app/lib/` tree (Flutter, feature-first, Clean Architecture)

```
lib/
  main.dart
  app.dart
  core/
    theme/
    constants/
    errors/                 # Result/Either Failure types, see ARCHITECTURE.md §7
    utils/
    extensions/
  config/
    env.dart
    firebase_options.dart
    remote_config_keys.dart
  services/
    analytics_service.dart
    crashlytics_service.dart
    notification_service.dart
    purchase_service.dart
  shared/
    widgets/
    models/
  features/
    auth/                    # email/password, Google/Apple sign-in, guest mode + linking
      presentation/  domain/  data/  providers/  widgets/  models/  test/
    onboarding/
    home/
    categories/
    search/
    coloring_engine/         # highest-complexity feature — see ARCHITECTURE.md §5
      presentation/          # canvas screen, palette bar, zoom controller widgets
      domain/                # entities: ColoringRegion, ColoringSession, FillRegionCommand/UndoCommand
      data/                  # repository impl, local cache (drift/Isar), region-buffer (regions.png) decoder
      providers/
      widgets/               # ColoringCanvas, PaletteBar, ZoomController
      models/
      test/
    favorites/
    downloads/
    photo_conversion/        # upload UI + job-status polling, calls API_SPEC.md generateColoringFromPhoto
    ai_generation/            # prompt UI + credit display, calls generateColoringFromPrompt
    subscriptions/            # paywall UI, billing SDK integration, calls verifyPurchase
    gamification/             # achievements, streaks, XP, daily challenge UI
    community/                # profiles, posts, comments, likes, reporting
    family/                   # familyAccounts management UI (parent side)
    kids_mode/                # simplified UI shell + route guard, see ARCHITECTURE.md §4
    settings/
  l10n/
test/
integration_test/
```

Feature folder names above are the same names used in [PRD.md](PRD.md) §5 and [ARCHITECTURE.md](ARCHITECTURE.md) §2 — kept identical across documents.

## 3. `colorzen-ai-service/` tree (Python, FastAPI, Cloud Run)

```
colorzen-ai-service/
  app/
    main.py                   # FastAPI entrypoint
    api/v1/
      photo_conversion.py     # POST /v1/convert-photo
      ai_generation.py        # POST /v1/generate-from-prompt
      jobs.py                 # GET /v1/jobs/{jobId}
      moderation.py           # POST /v1/moderate-prompt
    pipeline/
      preprocessing.py        # noise reduction (Pillow/OpenCV)
      quantization.py         # K-Means color quantization, k = difficulty tier color count
      region_detection.py     # connected-component labeling + region merge pass
      numbering.py            # palette/number assignment per region
      exporter.py              # writes manifest.json + regions.png + region_index.json
    providers/
      replicate_client.py     # hosted AI generation provider, abstracted per TECHNICAL_RISKS.md provider-risk mitigation
      moderation_client.py
    models/                    # pydantic request/response schemas, mirroring API_SPEC.md
    storage/
      gcs_client.py
    config.py                  # reads Secret Manager-backed API keys, see SECURITY.md §11
    worker.py                  # async job queue consumer
  tests/
  Dockerfile
  requirements.txt
  .github/workflows/
```

## 4. CI/CD workflow layout

- `colorzen-app/.github/workflows/flutter-ci.yml` — lint (`flutter_lints`/`very_good_analysis`), `flutter test`, build on every PR.
- `colorzen-app/.github/workflows/flutter-release.yml` — Fastlane-driven Play Store / App Store release lanes, triggered on release tags.
- `colorzen-ai-service/.github/workflows/ai-service-ci.yml` — `pytest`, Docker build, Cloud Run deploy on merge to main.

## 5. Naming/lint conventions

- Dart: `snake_case` filenames, `flutter_lints` (or `very_good_analysis` for stricter rules) as the analysis ruleset.
- Python: `black` for formatting, `ruff` for linting.
