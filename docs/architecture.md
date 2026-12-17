# Architecture and Phase 1 audit

The initial repo is the Flutter starter with SDK constraint ^3.13.3 and Android ID com.anime.anime_app. Preserve package IDs and platform directories. Android release signing is still the template debug configuration; configure real signing before distribution. iOS builds need macOS. The initial push has no approved branding or custom fonts in assets.

Dependency direction: app -> feature presentation -> application/provider -> domain/repository contracts -> data implementation; dependencies on infrastructure enter through providers. Small features can omit redundant layers.

Folder ownership:
- lib/app: shell, app initialization, routing.
- lib/core: config, network, storage/cache, errors, theme, responsiveness.
- lib/shared: generic reusable widgets, animations, extensions.
- lib/features: splash, home, catalog, explore, anime_details, player, schedule, library, auth, notifications, profile, settings, monetization, articles. Each uses data/domain/application/presentation as needed.
- lib/dev: design-system showcase (not production navigation).
- test/unit, test/widget, integration_test: quality checks.

Phase 1 implements configuration validation, ProviderScope, shared Dio provider, verified status contract and temporary diagnostic screen. Real screens, final theme, routing, repositories, caching and secure storage arrive in their designated phases. Only Riverpod and Dio are added now; avoid resolving unused plugins before they are needed.

Brand assets: the Phase 2 commit includes compact actual logo/emblem PNGs and original UI icons. Import the full kit using scripts/import-branding.ps1 -ZipPath <path> -GenerateNative; full-resolution and native generation remain a local task. Do not mix variants.

Live production connectivity, package resolution, Android/iOS builds and actual device playback remain unverified until checks run.
