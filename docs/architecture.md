# Architecture and Phase 1 audit

The initial repo is the Flutter starter with SDK constraint ^3.13.3. The Android application ID and iOS bundle ID were aligned with the registered Firebase apps: com.donghua4all.www. Preserve these identifiers and platform directories. Android release signing is still the template debug configuration; configure real signing before distribution. iOS builds need macOS. The initial push has no approved branding or custom fonts in assets.

Dependency direction: app -> feature presentation -> application/provider -> domain/repository contracts -> data implementation; dependencies on infrastructure enter through providers. Small features can omit redundant layers.

Folder ownership:
- lib/app: shell, app initialization, routing.
- lib/core: config, network, storage/cache, errors, theme, responsiveness.
- lib/shared: generic reusable widgets, animations, extensions.
- lib/features: splash, home, catalog, explore, anime_details, player, schedule, library, auth, notifications, profile, settings, monetization, articles. Each uses data/domain/application/presentation as needed.
- lib/dev: design-system showcase (not production navigation).
- test/unit, test/widget, integration_test: quality checks.

Phase 1 implements configuration validation, ProviderScope, shared Dio provider, verified status contract and temporary diagnostic screen. Real screens, final theme, routing, repositories, caching and secure storage arrive in their designated phases. Only Riverpod and Dio are added now; avoid resolving unused plugins before they are needed.

Brand assets: compact launcher, splash and UI artwork derived from the approved kit are committed, including native Android/iOS preview resources. Full-resolution masters are imported for release via scripts/import-branding.ps1. Outfit and Inter are bundled with OFL licenses.

Check the current GitHub Actions run for dependency, analyzer, widget, golden and build results. Device behavior and production API playback require separate verification.
