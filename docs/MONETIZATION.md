# ColorZen — Monetization Strategy

**Status**: Draft v1.0 (Phase 0 — Planning)

> **MVP v1 note**: At launch, **AdMob ads are the only revenue stream** — this is the entire monetization model for v1. Subscriptions/IAP, the credit system, and the free/premium feature matrix below describe the **Post-MVP** target once accounts exist; none of it is built for launch. See [PRD.md](PRD.md) and [ROADMAP.md](ROADMAP.md) for the MVP-first sequencing.

## 1. Revenue streams overview

1. **AdMob ads** (interstitial + rewarded) — free tier only.
2. **Subscriptions** — Monthly, Yearly, Lifetime (Google Play Billing / Apple In-App Purchases).
3. No separate per-artwork or per-pack IAP at v1 launch — kept simple to reduce purchase-decision friction and reduce store-listing/tax complexity for a solo founder; revisit post-launch with real usage data.

## 2. Pricing tiers

Benchmarked against the reference app's publicly listed pricing (~$9.99/mo, ~$23.99/3mo, ~$69.99/yr, ~$9.99 one-time ad-removal — see [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md) §4):

| Tier | Price | Notes |
|---|---|---|
| Monthly | **$6.99/mo** | |
| Yearly | **$39.99/yr** | ≈ $3.33/mo, ~52% cheaper than monthly — shown with a "Best Value" badge |
| Lifetime | **$89.99 one-time** | |

No standalone "remove ads only" tier at launch (reduces tier-decision complexity vs. the reference app's 4-option pricing page). These figures are **illustrative v1 assumptions** pending the founder's own pricing-experiment data (see §7) — must stay identical wherever referenced ([PRD.md](PRD.md), [ROADMAP.md](ROADMAP.md)).

## 3. Free vs. Premium feature matrix

| Feature | Free | Premium |
|---|---|---|
| Daily challenge | ✅ | ✅ |
| Full catalog access | Rotating free subset | Full catalog |
| Ads | Interstitial + rewarded | None |
| Hints | Limited per session | Unlimited |
| Offline downloads | Capped count | Unlimited |
| AI generation credits | 3/month (see §4) | Higher cap (e.g. 30/month) or unlimited-with-fair-use, tuned post-launch |
| Photo-to-coloring conversions | Limited per month | Unlimited |
| Cloud backup/sync | ✅ (core feature, not gated) | ✅ |
| Exclusive/seasonal categories | ❌ | ✅ |
| Family sharing of subscription | n/a | ✅ (one subscription covers a `familyAccounts` group, see [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md)) |

Cloud backup/sync is **not** premium-gated — treated as core product trust ("don't lose your progress"), consistent with the offline-first/true-sync differentiation positioning in [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md) §7.

## 4. AI generation credit system

Ties to `aiGenerations.creditsCost` in [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) and the rate limits in [SECURITY.md](SECURITY.md) §9. Free users: 3 prompt-generations/month, replenishable via rewarded ads (+1 credit per rewarded view, capped). Premium: materially higher monthly cap. Credit system exists specifically to bound the variable cost of hosted AI generation (see [ARCHITECTURE.md](ARCHITECTURE.md) decision and [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md)) — **an explicit monthly $ budget ceiling for AI generation costs has not yet been set by the founder; assumed ~$50/month for pre-launch bootstrap, to be revisited for live in-app usage before Phase 8** (flagged in [PRD.md](PRD.md) §8).

## 5. Ad strategy

- **Interstitial**: shown at natural breaks only — category-browse exit, session-end after completing/leaving an artwork. Never inside an active coloring canvas session.
- **Rewarded video**: offered for "+1 hint," "+1 AI generation credit," or "unlock this picture for free" — always opt-in, never forced.
- Frequency capped (e.g., max 1 interstitial per 5 minutes of active use) to protect the relaxation-app positioning from [REFERENCE_ANALYSIS.md](REFERENCE_ANALYSIS.md) §7.

## 6. Kids Mode monetization exception

**No ads of any kind in Kids Mode** (see [SECURITY.md](SECURITY.md) §5) — monetized only indirectly through the parent's own subscription via Family Mode sharing. This is a deliberate revenue tradeoff in exchange for COPPA-friendly simplicity and trust.

## 7. Paywall trigger strategy

- **Never** a hard paywall on first app open.
- Soft paywall after the Nth free artwork completion in a rolling period (exact N tuned post-launch via Remote Config).
- Contextual paywall when tapping a premium-locked category or exceeding free AI-generation/conversion limits.
- All paywall copy/timing parameters live behind Remote Config so they're A/B-testable without an app release (see §8).

## 8. Pricing/paywall experiment plan

Remote Config-backed experiment hooks built from day one (even pre-launch) for: price-tier display order, soft-paywall trigger threshold, rewarded-ad credit amount. This avoids retrofitting experimentation infra after launch.

## 9. Revenue projections caveat

Any dollar figures in this document or elsewhere in the planning set are **illustrative assumptions for planning purposes only**, not commitments or forecasts — appropriate given pre-launch, solo-founder uncertainty. Revisit pricing and the feature matrix once real conversion/retention data exists.
