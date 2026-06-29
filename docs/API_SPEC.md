# ColorZen — API Specification

**Status**: Draft v1.0 (Phase 0 — Planning). Field/collection names below must match [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) exactly.

> **MVP v1 note**: v1 ships with **zero custom backend** — no Cloud Functions, no Python service running live, no webhooks. The one-time AI-bootstrapped catalog generation (see [PRD.md](PRD.md) §5) runs the pipeline in §4 below as a local/offline script, not a deployed Cloud Run service. Everything in this document is the **Post-MVP** API surface, built out function-by-function as billing/AI-generation/community features ship.

## 1. Conventions

- **App ↔ Backend**: Firebase **Callable Functions** (not plain HTTPS) — they handle auth context (`context.auth`) automatically, simplifying client code and avoiding manual token plumbing.
- **Webhooks** (Play RTDN, App Store Server Notifications) and the **Python AI/photo service**: plain HTTPS endpoints, since these aren't called from an authenticated Flutter client context.
- All endpoints versioned; Callable Functions are versioned by deploy + Remote Config kill switches per function; the Python service uses a `/v1/` URL prefix.

## 2. Auth & authorization model

- Every Callable Function validates `context.auth` is present (reject `unauthenticated` otherwise).
- Custom claims on the Firebase Auth token: `premium: bool`, `admin: bool`, `ageBracket: string` — set server-side only (via a Cloud Function triggered on `subscriptions`/`users` writes), never client-settable.
- Kids-mode/child accounts: function-level checks reject calls to community/AI-generation endpoints when `ageBracket == "child"`, independent of and in addition to client-side route guards (see [ARCHITECTURE.md](ARCHITECTURE.md) §4) — server-side enforcement is the real boundary, client guard is UX only.

## 3. Cloud Functions catalog

| Function | Trigger | Request | Response | Notes |
|---|---|---|---|---|
| `generateColoringFromPhoto` | Callable | `{ photoStoragePath, difficulty }` | `{ jobId }` | Enqueues job; calls Python service `/v1/convert-photo` internally; checks per-user rate limit first (see [SECURITY.md](SECURITY.md) §9) |
| `generateColoringFromPrompt` | Callable | `{ prompt, difficulty }` | `{ jobId }` | Checks `aiGenerations` credit balance (see [MONETIZATION.md](MONETIZATION.md)) before enqueueing; rejected with `resource-exhausted` if insufficient credits |
| `getAIGenerationStatus` | Callable | `{ generationId }` | `{ status, resultArtworkId? }` | Reads `aiGenerations/{generationId}` |
| `verifyPurchase` | Callable | `{ platform, purchaseToken \| receiptData }` | `{ subscriptionStatus }` | Server-side-only receipt verification; writes `subscriptions/{uid}` — see [SECURITY.md](SECURITY.md) §6 |
| `onArtworkCompleted` | Firestore trigger on `userProgress/{uid}/artworks/{artworkId}` write where `completedAt` newly set | n/a | n/a | Updates XP/`profiles.xp`, checks achievement unlocks, increments `artworks.popularityScore` |
| `onCommunityPostCreated` | Firestore trigger on `communityPosts` create | n/a | n/a | Runs automated moderation pass (text + image), may set `isHidden: true` pending review |
| `reportContent` | Callable | `{ targetType, targetId, reason }` | `{ reportId }` | Writes `reports/{reportId}` |
| `dailyChallengeRotation` | Scheduled (daily, cron) | n/a | n/a | Publishes next `dailyChallenges/{dateId}` doc |

Standard error envelope for all Callable Functions: `{ code, message, retryable }`, using Firebase's standard `functions.https.HttpsError` codes (`unauthenticated`, `permission-denied`, `resource-exhausted`, `invalid-argument`, `internal`).

## 4. Python AI/Photo Service (`colorzen-ai-service`, deployed on Cloud Run — not Cloud Functions, since OpenCV/ML dependencies are too heavy for the Functions runtime)

Base path: `/v1/`

| Endpoint | Method | Request | Response |
|---|---|---|---|
| `/v1/convert-photo` | POST (multipart) | image file + `{ difficulty }` | `{ jobId }` |
| `/v1/generate-from-prompt` | POST | `{ prompt, difficulty }` | `{ jobId }` — internally calls the hosted AI provider (Replicate, Flux/SDXL — see [ARCHITECTURE.md](ARCHITECTURE.md) decision and [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)) then runs the same conversion pipeline below |
| `/v1/jobs/{jobId}` | GET | — | `{ status, manifestUrl?, error? }` |
| `/v1/moderate-prompt` | POST (internal only) | `{ prompt }` | `{ allowed, sanitizedPrompt, flags[] }` |

**Conversion pipeline** (`/v1/convert-photo` and the second half of `/v1/generate-from-prompt`), per difficulty tier color counts fixed across the product (Easy=10, Medium=20, Hard=40, Expert=80 — see [PRD.md](PRD.md), [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md)):

```
Image → Noise Reduction (Pillow/OpenCV) → Color Quantization (K-Means, k = tier color count)
      → Region Detection (connected-component labeling on quantized image)
      → Region merge pass (drop/merge regions below a minimum pixel-count threshold)
      → Number Assignment (palette index per region)
      → Export (manifest.json + regions.png + region_index.json, per ARCHITECTURE.md §5.1)
```

Only Cloud Functions enforce per-user rate limits and credit checks before calling this service — the Python service itself does not re-implement user-level quota logic, keeping it a stateless processing service.

## 5. Billing webhooks

- Google Play **Real-Time Developer Notifications (RTDN)** → HTTPS Cloud Function endpoint → re-verifies via Play Developer API → updates `subscriptions/{uid}`.
- Apple **App Store Server Notifications V2** → HTTPS Cloud Function endpoint → re-verifies via App Store Server API → updates `subscriptions/{uid}`.
- Both paths converge on the same internal "update subscription" logic used by `verifyPurchase`, avoiding duplicated verification logic.

## 6. Rate limiting & quota contracts

Enforced at the Cloud Function layer (before the Python service is ever called): per-uid daily caps on `generateColoringFromPhoto` and `generateColoringFromPrompt` calls, distinct from the credit-balance check (credits gate cost, rate limits gate abuse). See [SECURITY.md](SECURITY.md) §9 for exact limits.

## 7. Versioning strategy

Callable Functions: versioned by deploy, each gated behind a Remote Config flag so any function can be killed independently without an app release. Python service: `/v1/` prefix; breaking changes ship as `/v2/` with the old path kept until the app no longer calls it.
