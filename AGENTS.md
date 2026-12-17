# Donghua4All development standards

Project: anime_app (Android/iOS), existing Laravel backend kamrans262/anime-web, REST API v1. Read docs/backend-contract.md and docs/architecture.md before editing.

## Mandatory rules
- Feature-first MVVM, Riverpod dependency injection and modern Notifier/AsyncNotifier/FutureProvider. Keep temporary controller/UI state local; shared business state has one owner. Repositories coordinate data; widgets never call HTTP directly.
- Reuse components through composition, with generic widgets in shared and domain-specific widgets in their owning feature. Do not duplicate buttons, cards, forms, dialogs, loaders, pagination or request logic.
- Centralize theme, semantic colors, typography, spacing, radius, icons, assets, motion and responsive breakpoints. Match the website: #111111, #1D1D1D, #2A2A2A, #DC2626, #F87171, #FFB321, #EEEEEE, #AAAAAA, #333333. Outfit headings and Inter body when licensed bundled fonts are available.
- Responsive by available constraints: below 360, 360–599, 600–839, 840–1199, 1200+ dp. SafeArea, flexible slivers, text scaling, 48dp targets, reduced motion, keyboard-safe forms. Bottom navigation on compact widths, rail on expanded widths. No separate duplicate device screens.
- Every data view handles loading, error, empty, refresh, offline and pagination as relevant. Preserve visible content during refresh. Use reusable feedback and accessibility semantics.
- Use real API data and verified contract fields. Guest browsing and approved public playback; sign in only for personal features. No fake production data, invented routes, additional JS integrations or unsupported offline video downloads. Keep provider controls; use approved official embeds only.
- Respect 60/min API throttling, cancellation, deduplication, secure bearer storage, HTTPS in production, private account isolation and safe logs. Never persist video-source responses. No credentials in Git.
- Prefer native Flutter and minimal dependencies; add GoRouter, Hive CE, secure storage, cached images, animations, WebView and Firebase only as their phase needs them. No giant files or premature abstractions.
- Profile actual devices before making performance claims. Test unit, provider, widget, accessibility, responsive and integration workflows. Run dart format, flutter analyze, flutter test. Do not suppress warnings.
- Preserve existing working files; no destructive changes, backend modifications or release signing changes without review.

## Phases
1. Audit and foundation (committed; local verification pending).
2. Design tokens, reusable UI, responsive system, developer-only showcase (implemented; confirm current CI results; see docs/design-system.md).
3. API contracts, repositories, cache, auth and state (implemented; see docs/data-architecture.md).
4. Startup, adaptive shell and GoRouter (implemented; see docs/navigation.md).
5. Home, Explore/Search, Schedule (current; see docs/discovery.md).
6. Details, seasons, episodes, official playback.
7. Account, Library, Notifications, Profile.
8. Tests, security, accessibility, profiling and release.

Definition of done: consistent UI, shared components, clear state ownership, verified API, robust states, responsive and accessible layout, disposed resources and relevant passing tests. Report changes, checks actually run, limitations and remaining tasks after each phase.

Use official standalone material_ui for Flutter 3.50+. Keep CI green before claiming completion; do not suppress migration findings.

Native debug branding is committed; original full-resolution masters must replace the compact preview art before store submission. Keep generated launcher and splash assets synchronized. Golden tests use the committed Linux baseline; never auto-update it in normal CI.

Phase 5: discovery screens implemented and Android CI green; see docs/discovery.md. Phase 6: real details and official embedded playback; see docs/playback.md. Do not fabricate provider playback events or bypass provider restrictions.

Phase 7: account forms, paginated member library, profile and notifications; see docs/personalization.md. Firebase push delivery is not enabled without real configuration. Test account writes with fixtures only.
