# Discovery and guest Saved

Navigation: Home, Explore, Latest, Saved, Profile. Legacy schedule and library URLs redirect to Latest and Saved. Account library remains accessible through signed-in Profile; account follows, ratings and bookmarks are accessible from the watch page's account options. Device Saved is separate from account bookmarks and uses its own Hive box, namespaced by API origin; it survives app restarts and clearing public cache. It is not synced to the server.

Anime links resolve the first published episode of the earliest season that has episodes. Featured banners with an explicit latest episode link open that episode. Latest cards open their exact episode. Actual playback continues through approved embedded providers; no automatic bypass of provider play gestures. Anime with no episodes show an honest empty playback state and can be saved.

Home uses a tall cinematic hero, image gradient overlay, scale and fade on swipes, animated indicator and 6-second autoplay with reduced-motion, visibility and lifecycle checks. Featured selections remain authoritative and recent anime are the fallback. Latest and recent cards use two-column layouts. Explore retains debounced search and filters with a rounded search field. No server migration or API changes.
