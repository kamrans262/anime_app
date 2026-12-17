import '../../../core/network/json_contract.dart';

final class NamedItem {
  const NamedItem({required this.id, required this.name, required this.slug});
  final int id;
  final String name, slug;
  factory NamedItem.fromJson(Json j) => NamedItem(
    id: integer(j['id']),
    name: string(j['name']),
    slug: string(j['slug']),
  );
}

final class RatingSummary {
  const RatingSummary({
    required this.count,
    required this.average,
    required this.scale,
  });
  final int count, scale;
  final double? average;
  factory RatingSummary.fromJson(Json j) => RatingSummary(
    count: integer(j['count']),
    average: j['average'] == null ? null : number(j['average']).toDouble(),
    scale: integer(j['scale']),
  );
}

final class Anime {
  const Anime({
    required this.id,
    required this.title,
    required this.slug,
    required this.status,
    this.posterUrl,
    this.originalTitle,
    this.aliases,
    this.description,
    this.type,
    this.year,
    this.studio,
    this.genres = const [],
    this.webUrl,
    this.rating,
  });
  final int id;
  final String title, slug, status;
  final String? posterUrl, originalTitle, aliases, description, type, webUrl;
  final int? year;
  final NamedItem? studio;
  final List<NamedItem> genres;
  final RatingSummary? rating;
  factory Anime.fromJson(Json j) => Anime(
    id: integer(j['id']),
    title: string(j['title']),
    slug: string(j['slug']),
    status: string(j['status']),
    posterUrl: optionalString(j['poster_url']),
    originalTitle: optionalString(j['original_title']),
    aliases: j['aliases'] is List
        ? (j['aliases'] as List).whereType<String>().join(', ')
        : optionalString(j['aliases']),
    description: optionalString(j['description']),
    type: optionalString(j['type']),
    year: optionalInt(j['release_year']),
    studio: j['studio'] == null
        ? null
        : NamedItem.fromJson(object(j['studio'])),
    genres: j['genres'] == null
        ? const []
        : listOf(j['genres'], NamedItem.fromJson),
    webUrl: optionalString(j['web_url']),
    rating: j['rating'] == null
        ? null
        : RatingSummary.fromJson(object(j['rating'])),
  );
}

final class ReleaseSchedule {
  const ReleaseSchedule({required this.day, this.time, this.timezone});
  final String day;
  final String? time, timezone;
  factory ReleaseSchedule.fromJson(Json j) => ReleaseSchedule(
    day: string(j['day']),
    time: optionalString(j['time']),
    timezone: optionalString(j['timezone']),
  );
}

final class Season {
  const Season({
    required this.id,
    required this.animeId,
    required this.animeTitle,
    required this.number,
    required this.title,
    required this.status,
    this.posterUrl,
    this.bannerUrl,
    this.description,
    this.schedule,
    this.latestEpisode,
    this.latestEpisodeId,
    this.webUrl,
  });
  final int id, animeId, number;
  final String animeTitle, title, status;
  final String? posterUrl, bannerUrl, description, webUrl;
  final ReleaseSchedule? schedule;
  final num? latestEpisode;
  final int? latestEpisodeId;
  factory Season.fromJson(Json j) => Season(
    id: integer(j['id']),
    animeId: integer(j['anime_id']),
    animeTitle: string(j['anime_title']),
    number: integer(j['number']),
    title: string(j['title']),
    status: string(j['status']),
    posterUrl: optionalString(j['poster_url']),
    bannerUrl: optionalString(j['banner_url']),
    description: optionalString(j['description']),
    schedule: j['release_schedule'] == null
        ? null
        : ReleaseSchedule.fromJson(object(j['release_schedule'])),
    latestEpisode: j['latest_episode'] == null
        ? null
        : numberValue(j['latest_episode']),
    latestEpisodeId: optionalInt(j['latest_episode_id']),
    webUrl: optionalString(j['web_url']),
  );
}

num numberValue(Object? value) => number(value);

final class Episode {
  const Episode({
    required this.id,
    required this.seasonId,
    required this.animeId,
    required this.seasonNumber,
    required this.number,
    required this.title,
    this.description,
    this.thumbnailUrl,
    this.publishedAt,
    this.webUrl,
  });
  final int id, seasonId, animeId, seasonNumber;
  final num number;
  final String title;
  final String? description, thumbnailUrl, webUrl;
  final DateTime? publishedAt;
  factory Episode.fromJson(Json j) => Episode(
    id: integer(j['id']),
    seasonId: integer(j['season_id']),
    animeId: integer(j['anime_id']),
    seasonNumber: integer(j['season_number']),
    number: numberValue(j['number']),
    title: string(j['title']),
    description: optionalString(j['description']),
    thumbnailUrl: optionalString(j['thumbnail_url']),
    publishedAt: optionalDate(j['published_at']),
    webUrl: optionalString(j['web_url']),
  );
}

final class VideoSource {
  const VideoSource._({
    required this.id,
    required this.provider,
    required this.embed,
    this.language,
    this.quality,
  });
  final int id;
  final String provider;
  final Uri embed;
  final String? language, quality;
  factory VideoSource.fromJson(Json j) {
    final provider = string(j['provider']);
    final uri = Uri.parse(string(j['embed_url']));
    final trusted = switch (provider) {
      'youtube' =>
        uri.host == 'www.youtube-nocookie.com' &&
            RegExp(r'^/embed/[A-Za-z0-9_-]{11}$').hasMatch(uri.path),
      'dailymotion' =>
        (uri.host == 'www.dailymotion.com' &&
                RegExp(r'^/embed/video/[A-Za-z0-9]{1,32}$')
                    .hasMatch(uri.path)) ||
            (uri.host == 'geo.dailymotion.com' &&
                RegExp(r'^/player/[A-Za-z0-9_-]+\.html$').hasMatch(uri.path) &&
                RegExp(r'^[A-Za-z0-9]{1,32}$')
                    .hasMatch(uri.queryParameters['video'] ?? '')),
      'rumble' =>
        uri.host == 'rumble.com' &&
            RegExp(r'^/embed/v[A-Za-z0-9]+/$').hasMatch(uri.path),
      _ => false,
    };
    if (!trusted ||
        uri.scheme != 'https' ||
        uri.hasPort ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment) {
      throw const FormatException('Unsupported video source.');
    }
    return VideoSource._(
      id: integer(j['id']),
      provider: provider,
      embed: uri,
      language: optionalString(j['language']),
      quality: optionalString(j['quality']),
    );
  }
}

final class HomeFeed {
  const HomeFeed({
    required this.featured,
    required this.latest,
    required this.recent,
  });
  final List<Season> featured;
  final List<Episode> latest;
  final List<Anime> recent;
  factory HomeFeed.fromJson(Object? raw) {
    final j = envelope(raw);
    return HomeFeed(
      featured: listOf(j['featured'], Season.fromJson),
      latest: listOf(j['latest'], Episode.fromJson),
      recent: listOf(j['recent'], Anime.fromJson),
    );
  }
}

final class CatalogFilter {
  const CatalogFilter({this.query = '', this.genre, this.status, this.type});
  final String query;
  final String? genre, status, type;
  Json toQuery(int page) => {
    'page': page,
    'per_page': 20,
    if (query.trim().isNotEmpty) 'q': query.trim(),
    if (genre != null) 'genre': genre,
    if (status != null) 'status': status,
    if (type != null) 'type': type,
  };
  @override
  bool operator ==(Object other) =>
      other is CatalogFilter &&
      query == other.query &&
      genre == other.genre &&
      status == other.status &&
      type == other.type;
  @override
  int get hashCode => Object.hash(query, genre, status, type);
}
