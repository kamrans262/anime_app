# Phase 4 navigation and startup

GoRouter 18.x uses Material UI and a single Riverpod-owned router. StatefulShellRoute.indexedStack gives Home, Explore, Schedule, Library and Profile independent navigator state. Shared adaptive navigation chooses a rail or bottom bar by width. Re-selecting the current tab resets its branch location.

Home opens immediately while secure session restoration runs independently. Only a protected notification destination may wait for restoration; public browsing requires neither authentication nor a live connection. Compact navigation uses a lifted, stadium-shaped Material bar; expanded navigation retains the rail. Notification routes require a verified session; sign-in returns to an allowlisted internal destination. Library and profile remain accessible to guests with sign-in actions. Numeric anime and episode routes render real API data previews. Invalid destinations receive an explicit recovery page. Debug diagnostics remain accessible through Profile.

Home, Explore and Schedule have basic real-data entry views; the full visual design, filtering and schedule behavior are Phase 5. Full details and playback are Phase 6. The sign-in form and basic private previews are working foundations; full account registration/settings/library and notification UI are Phase 7. Android and iOS register the custom donghua4all://app scheme; supported numeric detail routes and internal destinations are allowlisted. Custom links carry navigation only, never secrets. OS link delivery on a physical device and HTTPS universal/app-link domain association remain unverified. iOS Runner uses the secure-storage plugin's Keychain entitlement in all three configurations.

No backend changes necessary. No APK upload; CI verifies builds only.
