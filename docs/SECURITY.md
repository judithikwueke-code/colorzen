# ColorZen — Security & Compliance

**Status**: Draft v1.0 (Phase 0 — Planning)

> **MVP v1 note**: v1 collects **no accounts and no personal data** beyond what the AdMob/Analytics SDKs themselves collect (device/advertising identifiers, standard mobile analytics) — this drastically shrinks the compliance surface versus the full design below (no user PII to protect, no COPPA-relevant child accounts since there's no account system at all). A Privacy Policy and an honest Google Play "Data Safety" form are still required at launch regardless, since AdMob/Analytics data collection alone triggers those requirements. §§1-2, 5, 6, 8 below describe **Post-MVP** controls that activate once accounts/billing/community/AI-generation ship; §3 (Storage rules for the static manifest bucket), §7 (input validation), §9 (rate limiting, once any backend exists), §11 (secrets), and §12 (incident response) are the parts still relevant to v1's minimal footprint.

## 1. Auth security

- Firebase Auth default password policies enforced (min length, breach detection).
- Sign in with Google, Sign in with Apple, and anonymous Guest Mode supported from Phase 1.
- **Guest-to-permanent linking**: anonymous Firebase Auth UID is preserved when a guest later signs up — `linkWithCredential` flow — so progress/favorites/downloads accumulated as a guest are not lost.
- Session/token handling via standard Firebase Auth SDK token refresh; no custom session tokens.

## 2. Firestore Security Rules (patterns per collection)

| Collection | Read | Write |
|---|---|---|
| `users/{uid}` | owner only | owner only (except `subscriptionStatus`, `ageBracket` — Cloud Functions/admin claim only) |
| `profiles/{uid}` | public if `isPublic == true` and not a child account, else owner only | owner only |
| `userProgress/{uid}/**` | owner only | owner only |
| `favorites/{uid}/**`, `downloads/{uid}/**` | owner only | owner only |
| `artworks/{id}` | public read | admin claim / Cloud Functions only |
| `categories/{id}`, `dailyChallenges/{id}` | public read | admin claim only |
| `subscriptions/{uid}` | owner read-only | Cloud Functions only (never direct client write — entitlements are never client-grantable) |
| `achievements/{id}` | public read | admin claim only |
| `userAchievements/{uid}/**` | owner only | Cloud Functions only |
| `aiGenerations/{id}` | owner only (`resource.data.uid == request.auth.uid`) | create: owner, with server-side credit/rate check in the Callable Function — not trusted from rules alone; updates: Cloud Functions only |
| `familyAccounts/{id}` | owner (`ownerUid`) or listed `memberUids` | owner only |
| `communityPosts/{id}` | public read where `isHidden == false` | create: any authenticated non-child user; `isHidden` field: Cloud Functions/admin claim only |
| `comments/**`, `likes/**` | public read (parent post not hidden) | create: any authenticated non-child user; delete: author or admin |
| `reports/{id}` | admin claim only | create: any authenticated user |
| `notifications/{uid}/**` | owner only | Cloud Functions only |

**Child-account specific rule**: any document under a uid where `users/{uid}.ageBracket == "child"` is explicitly denied read access from `communityPosts`/public-profile queries — enforced as an additional rule clause, not just app-level filtering, since rules are the actual security boundary.

## 3. Storage Security Rules

- `artworks/**`: public read once `artworks/{id}.publishedAt` is set; write restricted to the AI-service's service account / admin.
- `userUploads/{uid}/**`: read/write restricted to the owning uid and the AI-service's service account; auto-deleted per retention policy (see [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) §5).
- `communityPosts/**`: public read once the parent post is not hidden; write restricted to the authoring uid at upload time.

## 4. GDPR / UK GDPR compliance

- **Data subject rights**: in-app "Export my data" and "Delete my account" flows, both calling dedicated Callable Functions that respectively compile a JSON export or cascade-delete per [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) §5.
- **Lawful basis**: contract necessity (providing the service) for core account/progress data; consent for marketing notifications and (adult-only) ad personalization.
- **Data residency**: Firestore region assumed `nam5` (US multi-region) for v1 — flagged as an open assumption in [PRD.md](PRD.md) §8; revisit to `eur3` (EU multi-region) if EU/UK user concentration or legal advice warrants it before public launch.
- **Cookie/tracking consent**: required once the Web phase ships (Phase 3 platform rollout); not applicable to the Android/iOS app phases beyond standard ATT (App Tracking Transparency, iOS) and Play's data-safety disclosures.

## 5. COPPA & Kids Mode

- Children **never** get their own Firebase Auth identity/email. A `familyAccounts` document (owned by an adult `ownerUid`) holds `childProfiles: [{ uid, displayName, ageBracket, pinHash }]` — the "child uid" is a profile selector under the parent's authenticated session, not an independent account, which substantially reduces direct COPPA "operator collecting data from a child" exposure since the parent is the data controller's counterparty.
- In Kids Mode (active child sub-profile): **no ads of any kind** (not even contextual — simplest compliant default), no public profile, no community read/write access, no AI prompt generation (prompt-injection/safety risk too high for under-13 audience), simplified Easy-tier-only content by default.
- Aligns with the 2026 COPPA amendment direction (expanded retention/deletion timelines, stricter third-party data-sharing consent): data minimization for child profiles (no `email`, no `bio`, no location), explicit parental consent captured at family-account creation, and child-profile data deleted within the same retention window as full account deletion (§4) when a parent removes a child profile.

## 6. Secure billing

- **Server-side-only verification**: the client never grants itself entitlements. `verifyPurchase` and the RTDN/App Store Server Notification webhook handlers are the only writers of `subscriptions/{uid}` (see [API_SPEC.md](API_SPEC.md) §3, §5).
- **Replay-attack prevention**: `originalTransactionId` is checked against previously-consumed transaction IDs before granting/renewing entitlement.
- Lifetime purchases verified once and stored with `expiresAt: null`; periodic re-validation not required but the purchase token is retained for dispute/refund handling.

## 7. Input validation

- Callable Functions validate request shape (required fields, type, length) before any Firestore write or downstream call — reject with `invalid-argument` otherwise.
- Photo uploads: file-type allowlist (JPEG/PNG/WEBP) and max-size check enforced before the file ever reaches the OpenCV pipeline.
- AI prompts: length cap and a pre-filter pass before being sent to `/v1/moderate-prompt` (see §10).

## 8. Content moderation pipeline (community UGC)

- Automated pass on `communityPosts` create (`onCommunityPostCreated` trigger, see [API_SPEC.md](API_SPEC.md)): text moderation (keyword/embedding-based or hosted moderation API) + image moderation (NSFW/violence classifier) before a post is publicly visible; flagged content sets `isHidden: true` pending manual review.
- User-initiated `reportContent` flow feeds a `reports` review queue (status: `pending` → `reviewed` → `actioned`).
- Escalation: repeated violations tracked per-uid (strike count on `profiles` or a dedicated moderation doc) leading to posting suspension; full ban is a manual admin action for v1 (no automated permanent bans without review, to avoid false-positive harm).

## 9. Rate limiting

Per-uid daily caps, enforced in Cloud Functions before any downstream call (illustrative v1 defaults, tunable via Remote Config):
- AI prompt generation: free tier 3/day soft cap tied to credit balance (see [MONETIZATION.md](MONETIZATION.md)); hard rate-limit ceiling (abuse guard) of 20/day regardless of credits.
- Photo conversion: 10/day free, higher for premium.
- Community posting: 20 posts/day, 100 comments/day — abuse guard, not a monetization lever.

## 10. AI safety controls

- **Input moderation**: every prompt passes `/v1/moderate-prompt` before being sent to the hosted image-generation provider — keyword/embedding blocklist for v1, upgradeable to a hosted moderation API.
- **Output moderation**: generated images pass an NSFW/violence classifier before being stored as a public `artworks` doc or shown to the requesting user.
- **Kids Mode**: AI generation is entirely disabled, independent of moderation passing (see §5).
- **Abuse pattern detection**: repeated moderation rejections from the same uid logged and rate-limited/escalated (ties to §9).
- **Kill switch**: Remote Config flag to disable AI generation entirely app-wide if cost spikes or abuse is detected (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)).

## 11. Secrets management

- Firebase config via environment-specific config files (`dev`/`staging`/`prod` Firebase projects, see [ARCHITECTURE.md](ARCHITECTURE.md), [INITIAL_IMPLEMENTATION_STRATEGY.md](INITIAL_IMPLEMENTATION_STRATEGY.md)).
- Replicate (or chosen hosted AI provider) API key stored in Google Secret Manager, read only by the Python service's Cloud Run runtime — never present in the Flutter client bundle.

## 12. Incident response (solo-founder minimal)

- Documented runbook (short, in repo): how to rotate a leaked API key (Secret Manager + redeploy), how to kill-switch a feature via Remote Config without an app release, how to roll back a bad Firestore rules deploy (`firebase deploy --only firestore:rules` from the previous git tag).
