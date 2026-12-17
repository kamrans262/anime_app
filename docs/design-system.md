# Donghua4All shared design system

Use AppColors, AppTheme, AppSpacing, AppRadius, AppSizes, AppMotion and AppTypography. Outfit and Inter variable fonts are bundled from google/fonts under the SIL Open Font License; see assets/fonts. No runtime font downloads.

The Material UI implementation uses the official standalone material_ui package for Flutter 3.50. Reuse shared buttons, text fields, search bar, filter chips, progress bars, brand assets, image surfaces, responsive shell/header, adaptive navigation, lazy grids, feedback, skeletons and screen states. Use AnimeCard, EpisodeCard and SeasonCard for catalog content. Keep state ownership in Riverpod or the caller.

The developer-only showcase exercises the same components. Tests cover shared controls, navigation constraints, the showcase at four window sizes and API/configuration contracts. No fake catalog data in production.

Original full-resolution brand and native icon/splash files are supplied separately in Donghua4All_Brand_Kit.zip; import with scripts/import-branding.ps1 -ZipPath <path> -GenerateNative. Compact logo and emblem and matching SVGs are committed. Actual device playback and release signing are outside Phase 2.

Use CI to confirm analyzer, tests and Android debug builds. Do not claim passing checks until their results have been inspected.
