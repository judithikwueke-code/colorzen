# ColorZen — Database Schema (Firestore)

**Status**: Draft v1.0 (Phase 0 — Planning). This document is the single source of truth for Firestore collection names and field shapes — [API_SPEC.md](API_SPEC.md), [SECURITY.md](SECURITY.md), and [MONETIZATION.md](MONETIZATION.md) reference these names and must not redefine them differently.

> **MVP v1 note**: v1 uses **none of this**. The entire artwork catalog ships as a static JSON manifest (mirroring just the `artworks`/`categories` shape below) hosted on Cloud Storage or bundled in the app — no live Firestore database, no per-user documents, since v1 has no accounts. Every collection below (`users`, `userProgress`, `subscriptions`, `communityPosts`, etc.) is the **Post-MVP** target schema, built out collection-by-collection as each corresponding feature ships.

## 1. Design principles

- **Subcollections over deep arrays/maps** for anything that grows per-user-per-item (progress, favorites, downloads) — keeps parent documents small, avoids the 1MB Firestore document-size limit at scale, and allows per-item reads instead of pulling a whole blob.
- **Denormalized counters** (`likeCount`, `commentCount`, `popularityScore`) are written only by Cloud Functions triggers, never incremented directly by client writes — prevents race conditions and client-side cheating at "millions of users" scale.
- **Naming convention**: camelCase fields, plural collection names, `{uid}`/`{id}` path segments for ownership-scoped data.
- Every document that is likely to evolve carries a `schemaVersion` field (see §7).

## 2. Collections

### `/users/{uid}`
| Field | Type | Notes |
|---|---|---|
| email | string? | null for guest/anonymous |
| authProvider | string | `password` \| `google` \| `apple` \| `anonymous` |
| createdAt | timestamp | |
| lastLoginAt | timestamp | |
| isAnonymous | bool | |
| ageBracket | string | `adult` \| `teen` \| `child` |
| parentUid | string? | set only for child sub-accounts, see [SECURITY.md](SECURITY.md) §5 |
| subscriptionStatus | string | mirrors `subscriptions/{uid}.status`, denormalized for fast reads |
| fcmTokens | array<string> | for push notifications |

### `/profiles/{uid}`
| Field | Type | Notes |
|---|---|---|
| displayName | string | |
| avatarUrl | string | |
| bio | string? | |
| isPublic | bool | forced `false` for child accounts |
| level | number | gamification |
| xp | number | gamification |
| country | string? | optional |
| preferences | map | e.g. colorblind mode, text scale |

### `/userProgress/{uid}/artworks/{artworkId}`
| Field | Type | Notes |
|---|---|---|
| filledRegionIds | array<number> | sparse delta, see [ARCHITECTURE.md](ARCHITECTURE.md) §5.4 |
| percentComplete | number | 0.0–1.0 |
| lastColorUsed | number | |
| startedAt | timestamp | |
| updatedAt | timestamp | used for last-write-wins conflict resolution |
| completedAt | timestamp? | null until finished |
| timeSpentSeconds | number | |

### `/favorites/{uid}/items/{artworkId}`
| Field | Type |
|---|---|
| addedAt | timestamp |

### `/downloads/{uid}/items/{artworkId}`
| Field | Type | Notes |
|---|---|---|
| downloadedAt | timestamp | |
| sizeBytes | number | bookkeeping only; actual files live in local device storage, not Firestore |

### `/artworks/{artworkId}` (metadata only — binaries in Cloud Storage)
| Field | Type | Notes |
|---|---|---|
| title | string | |
| categoryIds | array<string> | |
| difficulty | string | `easy` (10 colors) \| `medium` (20) \| `hard` (40) \| `expert` (80) — fixed tiers, see [PRD.md](PRD.md) §5, [API_SPEC.md](API_SPEC.md) |
| colorCount | number | |
| sourceType | string | `curated` \| `ai_generated` \| `photo_converted` \| `licensed` |
| storagePath | string | points to `manifest.json`/`regions.png`/`region_index.json` per [ARCHITECTURE.md](ARCHITECTURE.md) §5.1 |
| thumbnailPath | string | |
| isPremium | bool | |
| isFeatured | bool | |
| isDailyChallenge | bool | |
| publishedAt | timestamp | |
| popularityScore | number | denormalized, Cloud-Function-maintained |
| tags | array<string> | |
| creatorAttribution | string? | e.g. AI prompt/seed reference, see [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md) differentiator #10 |
| schemaVersion | number | |

### `/categories/{categoryId}`
| Field | Type |
|---|---|
| name | string |
| slug | string |
| iconUrl | string |
| sortOrder | number |
| isActive | bool |

### `/dailyChallenges/{dateId}` (dateId = `YYYY-MM-DD`)
| Field | Type |
|---|---|
| artworkId | string |
| bonusXp | number |
| bonusRewardType | string |

### `/subscriptions/{uid}`
| Field | Type | Notes |
|---|---|---|
| tier | string | `free` \| `premium_monthly` \| `premium_yearly` \| `lifetime` — pricing in [MONETIZATION.md](MONETIZATION.md) |
| platform | string | `google_play` \| `app_store` |
| originalTransactionId | string | used for replay-attack prevention, see [SECURITY.md](SECURITY.md) §6 |
| expiresAt | timestamp? | null for lifetime |
| autoRenewing | bool | |
| status | string | `active` \| `expired` \| `cancelled` \| `grace_period` |
| lastVerifiedAt | timestamp | |

### `/achievements/{achievementId}` (static catalog)
| Field | Type |
|---|---|
| name | string |
| description | string |
| iconUrl | string |
| criteriaType | string |
| criteriaThreshold | number |
| xpReward | number |

### `/userAchievements/{uid}/unlocked/{achievementId}`
| Field | Type |
|---|---|
| unlockedAt | timestamp |

### `/aiGenerations/{generationId}`
| Field | Type | Notes |
|---|---|---|
| uid | string | |
| prompt | string | raw user input |
| sanitizedPrompt | string | post-moderation |
| status | string | `queued` \| `processing` \| `completed` \| `failed` \| `rejected_moderation` |
| resultArtworkId | string? | set on success |
| creditsCost | number | ties to [MONETIZATION.md](MONETIZATION.md) credit system |
| createdAt | timestamp | |
| moderationFlags | array<string> | |

### `/familyAccounts/{familyId}`
| Field | Type | Notes |
|---|---|---|
| ownerUid | string | parent's uid |
| memberUids | array<string> | |
| childProfiles | array<map> | `{ uid, displayName, ageBracket, pinHash }` — see [SECURITY.md](SECURITY.md) §5 |
| sharedSubscriptionId | string? | |

### `/communityPosts/{postId}`
| Field | Type | Notes |
|---|---|---|
| authorUid | string | |
| artworkId | string | |
| caption | string | |
| imageUrl | string | |
| likeCount | number | denormalized |
| commentCount | number | denormalized |
| createdAt | timestamp | |
| isHidden | bool | settable only by Cloud Functions/admin claim |
| reportCount | number | |

### `/comments/{postId}/items/{commentId}`
| Field | Type |
|---|---|
| authorUid | string |
| text | string |
| createdAt | timestamp |
| isHidden | bool |

### `/likes/{postId}/items/{uid}`
| Field | Type |
|---|---|
| createdAt | timestamp |

### `/reports/{reportId}`
| Field | Type |
|---|---|
| reporterUid | string |
| targetType | string (`post` \| `comment` \| `profile`) |
| targetId | string |
| reason | string |
| status | string (`pending` \| `reviewed` \| `actioned`) |
| createdAt | timestamp |

### `/notifications/{uid}/items/{notificationId}`
| Field | Type |
|---|---|
| type | string |
| payload | map |
| isRead | bool |
| createdAt | timestamp |

## 3. Composite indexes (initial set)

- `artworks`: `categoryIds[] ASC, difficulty ASC, isPremium ASC, publishedAt DESC`
- `artworks`: `isDailyChallenge ASC, publishedAt DESC`
- `communityPosts`: `isHidden ASC, createdAt DESC`
- `aiGenerations`: `uid ASC, createdAt DESC`
- `userProgress/{uid}/artworks`: `updatedAt DESC` (per-user, for "continue coloring" surfaces)

## 4. Storage bucket layout

```
gs://colorzen-prod/
  artworks/{artworkId}/manifest.json
  artworks/{artworkId}/regions.png
  artworks/{artworkId}/region_index.json
  artworks/{artworkId}/thumbnail.webp
  artworks/{artworkId}/preview.webp
  userUploads/{uid}/{uploadId}.jpg        // raw photo for photo-conversion, deleted post-conversion
  communityPosts/{postId}/{imageId}.webp
```
Parallel `colorzen-staging` and `colorzen-dev` buckets for the other two Firebase environments (see [ARCHITECTURE.md](ARCHITECTURE.md) and [INITIAL_IMPLEMENTATION_STRATEGY.md](INITIAL_IMPLEMENTATION_STRATEGY.md)).

## 5. Data lifecycle & retention

- `userUploads/{uid}/*` auto-deleted (Cloud Function or Storage lifecycle rule) once the corresponding `aiGenerations` job reaches `completed` or `failed`, and always within 24h regardless — minimizes retention of user-uploaded photos.
- Account deletion (GDPR/COPPA "right to erasure") cascades: `users/{uid}`, `profiles/{uid}`, `userProgress/{uid}/*`, `favorites/{uid}/*`, `downloads/{uid}/*` deleted; `communityPosts` authored by the user are anonymized (`authorUid` cleared) rather than deleted outright if they have replies/likes from other users, to avoid breaking community-thread integrity — flagged in [SECURITY.md](SECURITY.md) §4 as the GDPR-compliant approach for shared content.
- `aiGenerations` docs with `status: queued` older than 24h are TTL-expired (Firestore TTL policy) — treated as abandoned jobs.

## 6. Relationships

`artworks.categoryIds[]` → `categories.{categoryId}` · `userProgress/{uid}/artworks/{artworkId}` → `artworks.{artworkId}` · `subscriptions/{uid}` → `users.{uid}` · `aiGenerations.resultArtworkId` → `artworks.{artworkId}` · `familyAccounts.memberUids[]` → `users.{uid}` · `communityPosts.artworkId` → `artworks.{artworkId}` · `comments`/`likes` are subcollections of `communityPosts.{postId}` · `reports.targetId` → polymorphic, resolved via `targetType`.

## 7. Migration/versioning strategy

Documents likely to evolve (`artworks`, `aiGenerations`) carry a `schemaVersion` number field. Cloud Functions reading these documents check `schemaVersion` and apply migration logic for older versions rather than requiring a one-shot bulk migration — acceptable for a solo founder's operational bandwidth (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)).
