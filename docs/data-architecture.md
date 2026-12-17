# Phase 3 data architecture

Actual Laravel controllers reviewed: CatalogController, AccountController, LibraryController, NotificationController, Accounts, Library, Inbox, MemberToken and VideoProvider.

- Dio gateway centralizes JSON requests, same-origin paths, error mapping and 429 cooldown. No automatic mutation retries or logging of tokens.
- Hive CE bounded public cache (150 entries, max 500k characters per entry, 7-day fallback) is environment-namespaced; memory fallback if local storage unavailable. Fresh data avoids network; transient failures return marked stale data; missing/forbidden content removes its cached response. Identical concurrent public reads are deduplicated. No persistent video source or account response cache.
- Catalog models support nullable metadata and Laravel top-level pagination; public repository covers home, featured, latest, anime/seasons/episodes, schedule, genres, filters and official source URLs. Search uses the existing animes endpoint. Video responses are not cached.
- Auth uses opaque bearer tokens, 30-day backend expiry, secure storage and /me restoration. Member API requests are scoped to an authenticated session; unauthorized responses clear the matching session; logout removes local credentials even offline. Private state never persists in Hive. No refresh-token endpoint exists.
- Library provides bookmark/follow/rating state, optimistic updates with rollback, paginated lists and watch history writes. Notifications include inbox, unread count, preferences and device registration contract; FCM platform setup is later.
- Phase 4/5 will consume these providers in real screens. This phase does not claim an implemented player or full user-facing auth screens.

Automated tests use mocked HTTP responses, not production writes. Live API availability is a separate check. No backend change was needed for the verified contract.
