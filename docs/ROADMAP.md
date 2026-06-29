# ColorZen — Roadmap

**Status**: Draft v1.0 (Phase 0 — Planning)

## Pacing assumptions

Solo founder, AI-assisted development. Durations below assume roughly 15-25 effective focused hours/week and are stated in **relative months/weeks from project start**, not fixed calendar dates — re-baseline quarterly. These are **estimates, not commitments**; add ~20% contingency on top of any total. Gamification (Phase 6) and Community (Phase 7) are the phases most likely to slip and the most defensible to cut/defer if bandwidth gets tight (see [TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #5).

## Phase table

| Phase | Name | Target duration | Key exit criteria | Key risk |
|---|---|---|---|---|
| 0 | Planning | 2-3 weeks | This 12-document package reviewed & approved by founder | Scope creep in docs themselves |
| 1 | Flutter Setup, Navigation, Theme, Auth, CI/CD | 3-4 weeks | Authed (incl. guest) user can navigate a themed shell app; CI green on PRs | Firebase project misconfiguration |
| 2 | Coloring Engine | 5-7 weeks | One real artwork fully fillable, zoomable, undo/redo, autosaved, offline-capable | Rendering performance on low-end devices ([TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #1) |
| 3 | Content System | 3-4 weeks | Categories, search, favorites, downloads, daily content working against real Firestore data | Index/query design gaps |
| 4 | Photo Conversion Engine | 6-8 weeks | Python pipeline converts a real photo to a coloring page end-to-end at all 4 difficulty tiers; bootstrap catalog generation underway | CV pipeline accuracy at scale ([TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #3) |
| 5 | Ads, Subscriptions, Premium, Billing | 3-4 weeks | Real purchases verified server-side; ads live; premium gating enforced | Billing verification edge cases |
| 6 | Gamification | 4-5 weeks | Daily rewards, achievements, streaks, opt-in leaderboards live | Most cuttable phase under time pressure |
| 7 | Community | 4-6 weeks | Profiles, sharing, moderation queue live and founder has committed to ongoing review | Standing moderation operational burden ([TECHNICAL_RISKS.md](TECHNICAL_RISKS.md), Ongoing Operational Risk) |
| 8 | AI Generation | 4-6 weeks | In-app prompt-to-coloring-page live, credit-capped, moderated | AI cost/safety ([TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #2) |
| 9 | Production Hardening | 3-4 weeks | Performance/security/accessibility pass complete; crash-free sessions target met | Discovering late-stage architectural gaps |
| 10 | Launch | 2-3 weeks | Store assets, ASO, privacy policies, release automation, marketing plan ready; public launch | Store policy compliance ([TECHNICAL_RISKS.md](TECHNICAL_RISKS.md) #7) |

**Total estimate: ~11-14 months to an Android launch candidate**, solo + AI-assisted. iOS and Web platform phases (see [PRD.md](PRD.md) §4) are sequenced **after** Android launch and are not separately broken out in this table — to be planned in detail once Android ships.

## Milestones

- **M1**: First coloring session works end-to-end locally (no backend) — end of Phase 2.
- **M2**: Closed alpha with real Firebase backend (auth, sync, content) — end of Phase 3.
- **M3**: AI-bootstrapped catalog of a meaningful initial size ready — during Phase 4.
- **M4**: Play Store internal testing track live — end of Phase 9.
- **M5**: Public launch — end of Phase 10.

## Contingency

Add ~20% buffer to the total estimate above. If a phase is trending over budget, prefer cutting scope within Gamification or Community before slipping the Coloring Engine or Photo Conversion Engine phases, since the latter two are the core product's technical foundation.
