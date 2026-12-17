# Donghua4All

Flutter mobile frontend for the existing Donghua4All Laravel service.

Phase 1 foundation: environment configuration, initial Riverpod dependency injection, Dio health check, basic brand palette and platform display name. The diagnostic screen verifies the real public status endpoint; it is not the final UI.

## Windows development

From PowerShell:

```powershell
cd C:\laravel-projects\anime_app; git pull --ff-only origin main; flutter pub get; dart format lib test; flutter analyze; flutter test; flutter run
```

Existing Dart SDK constraint: ^3.13.3. Resolve dependencies on a matching Flutter SDK. Commit the resulting pubspec.lock after successful resolution; it is not regenerated in this remote edit.

Production uses the default API URL. For another HTTPS environment use:

```powershell
flutter run --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://your-staging-host/api/v1
```

Development HTTP configuration is allowed by AppConfig but may require explicit debug-only platform network settings; do not weaken release transport security.

Run the local audit:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\phase1-audit.ps1
```

Brand assets are not yet committed. Import the selected existing kit with scripts/import-branding.ps1, then generate native icons locally. See docs/architecture.md, docs/backend-contract.md and AGENTS.md.

Android and iOS are target platforms; desktop/web starter files are retained, not declared supported releases. No Laravel changes.
