# Compact episode screen

A single official provider WebView displays real playback controls and native fullscreen. The compact toolbar switches sources and reloads the active player; no fake progress, downloads, direct video scraping or proxying. The original provider determines which play, quality, captions and seek controls are available.

Anime title, S-number season buttons, an ascending horizontally scrolling numbered episode rail and two-column related catalog. Episodes are loaded by visible 20-item pages, with a bounded binary search for the current episode. Only published API content is shown. Related titles share a genre when available; otherwise the section is labeled More to explore. Watch progress is available through the header history icon.

Android splash: restore the supplied original brand kit before device builds. Run scripts/import-branding.ps1 -ZipPath with the original ZIP or extract the supplied splash-only update over the repository. The 768px original splash is used by the pre-Android 12 launch drawable at 300dp; Android 12+ uses the original 1152px safe-zone splash art. The system controls the Android 12+ icon size. The Flutter splash scales the original full wordmark responsively, without adding startup delay. GitHub retains preview assets until the original binaries are imported locally.
