# Phase 7 — Personalization

The shared authentication form supports sign-in, registration, password confirmation and email-based recovery. Laravel's account rules include a 12-character minimum on new passwords and a 72-byte UTF-8 maximum. Recovery retains the backend's neutral response and uses its existing website reset link. No production accounts are created during automated tests.

Profile supports editing the name, checking/resending email verification, changing the password, signing out, clearing public cache and reading bundled licenses. The existing backend revokes sessions when passwords change.

Library exposes saved anime, followed shows and watch history with page controls and confirmed removal. Page providers are keyed by the opaque account scope and page number; mutations invalidate related page families. Notifications support pagination, local date grouping, read/read-all, linked content and server-backed preferences. Optional Firebase registration, permission handling, token refresh, inbox refresh and notification-tap handling are implemented; see docs/push-setup.md. Actual Firebase configuration, signed device delivery and server sender setup remain separate.

Phase 6 formatting exports have been applied. Its Android build and 46 tests passed; physical playback and latest iOS verification are separate. Phase 7 verification is in GitHub Actions, with no APK artifact upload. No backend changes are required for these existing contracts.
