# Donghua4All shared design system

Use AppColors, AppTheme, AppSpacing, AppRadius, AppSizes, AppMotion and AppTypography. Outfit and Inter variable fonts are bundled from google/fonts under the SIL Open Font License; see assets/fonts. No runtime font downloads.

The Material UI implementation uses the official standalone material_ui package for Flutter 3.50. Reuse shared buttons, text fields, search bar, filter chips, progress bars, brand assets, image surfaces, responsive shell/header, adaptive navigation, lazy grids, feedback, skeletons and screen states. Use AnimeCard, EpisodeCard and SeasonCard for catalog content. Keep state ownership in Riverpod or the caller.

The developer-only showcase exercises the same components. Tests cover shared controls, navigation constraints, the showcase at four window sizes and API/configuration contracts. No fake catalog data in production.

Native Android legacy/adaptive/themed launcher icons, notification mark and splash resources, plus iOS launcher and splash previews, are committed. The artwork is derived from the supplied kit at reduced resolution and color depth for testing; the original full-resolution masters remain in Donghua4All_Brand_Kit.zip and should be imported before release. Native generation is not needed for normal debug builds. Actual device playback and release signing are outside Phase 2.

Use CI to confirm analyzer, tests and Android debug builds. Do not claim passing checks until their results have been inspected.

Motion: reusable press scaling and a shared skeleton pulse respect reduced motion; skeleton groups use one ticker. CI compares a committed visual baseline for shared controls, runs layout tests at 320×640, 390×844, 840×1000 and 844×390, and checks semantics/tap targets at double text scale. The golden baseline is canonical for Linux CI.
