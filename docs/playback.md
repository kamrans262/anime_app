# Phase 6 — Anime details and official playback

Anime detail routes display real catalog metadata, banner/poster, rating summary, genre, expandable synopsis, season selection and paginated episodes. Member controls use the existing optimistic bookmark/follow/rating actions; guest actions return to the intended route after sign-in.

Video sources are loaded from the uncached rights-confirmed endpoint. The platform WebView uses only validated official YouTube, Dailymotion and Rumble embeds. Main-frame navigation is limited to the chosen embed; HTTPS subframes are provider managed. The WebView requests no app bearer credentials, denies permissions, respects user-initiated playback and sets YouTube's documented application referrer. It uses no custom JavaScript bridge, no stream extraction, no proxies, no downloads and does not bypass provider controls. Android handles native fullscreen callbacks; iOS uses WKWebView's native media playback. Backgrounding discards the player and requires explicit resume. Replacing an episode/source removes its previous widget.

Previous/next navigation searches the existing descending paginated episode list, fetching only necessary pages and adjacent boundaries. No extra Laravel routes are needed. Progress is explicitly entered by the viewer or marked watched; do not synthesize elapsed time as a playback position. Exact automatic position tracking/resume requires an officially supported player event integration, which is not implemented for these opaque embeds. Provider availability, playback and fullscreen on physical devices must be verified; successful CI builds do not establish playback.

No APK artifact upload.
