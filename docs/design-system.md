# Phase 2 design system

Use the brand colors, AppTheme, AppSpacing, AppRadius, AppSizes, AppMotion and AppTypography. Fonts use the system Material fallback until licensed Outfit and Inter font files are provided. Avoid arbitrary styles and duplicated components.

Widgets introduced: AppButton (five variants, loading, disabled, full width), AppIconButton, AppTextField, BrandLogo, BrandIcon, ResponsiveContainer, AdaptiveSliverGrid, AdaptiveNavigation, SectionHeader, AppStateView, AppSkeleton, AppFeedback, AppBadge, AppImage and AnimeCard. These are presentation-only. The diagnostic page reuses them, and its debug-only design system link opens interactive previews. No fake catalog data in production.

The checked-in logo and emblem are lightweight derived PNGs from the uploaded kit; the 12 UI SVGs are exact kit artwork. Run scripts/import-branding.ps1 with the original ZIP to replace those previews with the full-resolution originals and install native launcher/splash art. The script also copies website assets when a local Laravel checkout is supplied. Use a single selected kit across platforms. All generated native outputs and asset changes should be reviewed and committed locally.

Static skeletons and built-in Material motion are deliberately used initially. Add brand motion and persistent image caching in their later phases. The design system is not the full streaming app.
