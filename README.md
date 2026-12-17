# Donghua4All

Flutter mobile frontend for the existing Donghua4All Laravel service.

## Windows development

```powershell
cd C:\laravel-projects\anime_app; git pull --ff-only origin main; flutter pub get; flutter run
```

Flutter 3.50.3 and Dart ^3.13.3 are the CI toolchain. Use the committed dependency lockfile. The app starts with the branded five-tab shell and basic real API content. Debug diagnostics and design system are accessible from Profile > Developer tools. Full discovery polish, streaming and personal features follow in later phases.

CI checks formatting, dependency resolution, analyzer, all unit/widget/visual tests, and Android debug compilation. CI compiles Android and iOS for verification; it does not publish APKs. The visual baseline uses the pinned Linux CI renderer; exact pixels can differ on other host operating systems.

## Branding

The repo has working compact branded launcher/splash artwork and UI icons for development, based on the supplied kit. Outfit and Inter are bundled with their licenses. The compact raster sources are reduced-resolution previews, not release-quality masters. Before store distribution, use the original Donghua4All_Brand_Kit.zip to install the full resolution originals:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\import-branding.ps1 -ZipPath "$HOME\Downloads\Donghua4All_Brand_Kit.zip" -GenerateNative
```

No branding import is required to run the debug app. Review generated files before committing. Use the same approved kit for website and app.

## Environment

Production uses the default HTTPS API. To target a staging server:

```powershell
flutter run --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://your-staging-host/api/v1
```

See AGENTS.md, docs/architecture.md, docs/design-system.md and docs/backend-contract.md. Android and iOS are the target platforms; desktop/web starter files are retained, not supported release targets. No Laravel changes in the design-system phase.
