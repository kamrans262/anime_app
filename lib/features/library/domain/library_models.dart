import '../../../core/network/json_contract.dart';

final class AnimeMemberState {
  const AnimeMemberState({
    required this.bookmarked,
    required this.following,
    this.rating,
  });
  final bool bookmarked, following;
  final int? rating;
  factory AnimeMemberState.fromJson(Json j) => AnimeMemberState(
    bookmarked: boolean(j['bookmarked']),
    following: boolean(j['following']),
    rating: optionalInt(j['rating']),
  );
  AnimeMemberState withBookmark(bool value) =>
      AnimeMemberState(bookmarked: value, following: following, rating: rating);
  AnimeMemberState withFollow(bool value) => AnimeMemberState(
    bookmarked: bookmarked,
    following: value,
    rating: rating,
  );
  AnimeMemberState withRating(int? value) => AnimeMemberState(
    bookmarked: bookmarked,
    following: following,
    rating: value,
  );
}

final class WatchEntry {
  const WatchEntry({
    required this.episodeId,
    required this.animeId,
    required this.animeTitle,
    required this.seasonNumber,
    required this.episodeNumber,
    required this.position,
    required this.completed,
    this.duration,
    this.thumbnailUrl,
    this.watchedAt,
  });
  final int episodeId, animeId, seasonNumber, position;
  final num episodeNumber;
  final String animeTitle;
  final int? duration;
  final bool completed;
  final String? thumbnailUrl;
  final DateTime? watchedAt;
  factory WatchEntry.fromJson(Json j) => WatchEntry(
    episodeId: integer(j['episode_id']),
    animeId: integer(j['anime_id']),
    animeTitle: string(j['anime_title']),
    seasonNumber: integer(j['season_number']),
    episodeNumber: number(j['episode_number']),
    position: integer(j['position_seconds']),
    duration: optionalInt(j['duration_seconds']),
    completed: boolean(j['completed']),
    thumbnailUrl: optionalString(j['thumbnail_url']),
    watchedAt: optionalDate(j['watched_at']),
  );
  double? get progress => duration == null || duration! <= 0
      ? null
      : (position / duration!).clamp(0.0, 1.0).toDouble();
}
