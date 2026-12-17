# Phase 3 data architecture

Source contracts reviewed in the Laravel repository: CatalogController, AccountController, LibraryController, NotificationController, Accounts, Library, Inbox, MemberToken and VideoProvider.

- Central Dio gateway for same-origin JSON requests, structured failures and server-requested 429 cooldown. No token logging, redirects or automatic mutation retries.
- Hive CE bounded public cache (150 entries, max 500k characters per entry, seven-day fallback) with environment namespace, transient-failure stale fallback and in-memory fallback when storage fails. Identical concurrent public reads share the request. A separate cached home snapshot provider allows immediate cached rendering while the normal home provider revalidates expired data. No private or video-source persistence.
- Typed catalog and Laravel pagination models with public home, featured, latest, anime, seasons, episodes, genres, schedule, filters and canonical official embeds.
- Auth restores via /me, stores only credentials and expiry in platform secure storage, uses backend opaque bearer tokens, handles expiry and local sign-out. The app has no refresh-token endpoint. A transient restore failure retains credentials for explicit retry.
- Each login has an opaque session-scope identity. Private library and notification providers change identity with the session and do not carry previous account data across logins; the member gateway cancels its requests when invalidated.
- Library provides bookmark/follow/rating optimistic state with rollback and list invalidation, history actions, and paginated repository calls. Notifications provide inbox/unread count, preferences, read actions and device registration contract. Push configuration is deferred.
- Screen integration, search UI debouncing, final player and actual login forms are subsequent phases. No fake content is shown in production.
- Test fixtures do not write production data. The separate live-api job checks only public status and home. Android and iOS builds are verified in CI; no APK delivery required.
