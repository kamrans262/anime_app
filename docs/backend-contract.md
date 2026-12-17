# Laravel REST API v1

Source: https://github.com/kamrans262/anime-web/blob/main/routes/api.php
Default base: https://lively-azure-snail-57.hostingersite.com/api/v1
Source verified; deployed responses still require testing.

Public GET routes (all IDs numeric):
- status, home, featured, latest, schedule, genres, search, animes
- animes/{id}, animes/{id}/seasons, seasons/{id}, seasons/{id}/episodes
- episodes/{id}, episodes/{id}/sources
- articles, articles/{id}, ads

Status envelope: {"data":{"name":"Donghua4All","api_version":"v1","status":"ok"}}.
Home envelope: data.featured (seasons), data.latest (episodes), data.recent (anime).
Catalog/search filters q, genre slug, status (upcoming/ongoing/completed), type (series/movie), per_page (1–50, default 20). Laravel paginated endpoints return data and pagination fields at top level. Detail/list envelopes usually use data. IDs are numeric, not slugs.
Video sources: id, provider, embed_url, language, quality. Only published episodes and rights-confirmed normalized official YouTube, Dailymotion, Rumble embeds. Cache-Control private, no-store. Do not persist sources or invent direct stream URLs.

Public POST: auth/register, auth/login, auth/forgot-password. Login requires email, password, device_name.
Authenticated (MemberToken bearer):
- GET me; PATCH me; POST auth/logout, auth/resend-verification; PUT auth/password.
- GET bookmarks, follows, watch-history; PUT/DELETE bookmarks/{id}, animes/{id}/follow, watch-history/{id}, animes/{id}/rating; GET animes/{id}/my-state.
- GET notifications; POST notifications/read-all; PATCH notifications/{id}/read; GET/PUT notification-preferences; PUT/DELETE devices.

60 requests/minute group throttle; additional limits for auth and sensitive operations. Tokens are custom opaque hex bearer credentials, not Sanctum or JWT. Do not log or store them in general caches. Handle 401, 403, 404, 422, 429 and 5xx. Review controllers and tests before implementing each endpoint; this document is a route inventory, not a substitute for full response schemas.
