# Phase 5 — Content discovery

Home uses live home feed or a validated cached snapshot during loading. FeaturedSlider supports manual navigation and automatic advancement only when visible, active and reduced motion is disabled. The user can pause autoplay. All artwork is from API responses, with shared fallbacks. Continue watching uses only the current member's history. Latest episodes open a paginated dedicated route. Recent anime use reusable cards and lazy horizontal scrolling.

Explore uses a responsive lazy sliver grid, explicit pagination, search debouncing (400 ms), and the verified backend query/genre/status/type parameters. Typed searches are not persisted and obsolete typed requests are cancelled on provider disposal. Anonymous non-search catalog results remain eligible for bounded offline cache. Filtering resets pagination via provider identity. No invented popularity/trending data.

Schedule groups recurring releases by weekday, preserves the API's supplied timezone, displays unknown times explicitly, supports filtering and pull-to-refresh. No fabricated countdowns or device-local release time conversion.

The player and full details are Phase 6; advanced account and notification functionality are Phase 7. Artwork currently uses Flutter's decoded in-memory image cache; persistent disk image caching and device performance profiling remain future improvements. No APK delivery.
