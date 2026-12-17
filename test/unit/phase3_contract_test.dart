import 'package:anime_app/core/network/json_contract.dart';
import 'package:anime_app/features/auth/domain/member.dart';
import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/library/domain/library_models.dart';
import 'package:anime_app/features/notifications/domain/notification_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('home and pagination use Laravel envelopes', () {
    final anime = {
      'id': 9,
      'slug': 'test',
      'title': 'Fixture',
      'status': 'ongoing',
      'poster_url': null,
    };
    final home = HomeFeed.fromJson({
      'data': {
        'featured': [],
        'latest': [],
        'recent': [anime],
      },
    });
    expect(home.recent.single.id, 9);
    final page = Page.fromJson({
      'data': [anime],
      'current_page': 1,
      'last_page': 2,
      'total': 21,
    }, Anime.fromJson);
    expect(page.hasMore, isTrue);
    expect(page.items.single.genres, isEmpty);
  });
  test('episode decimal numbers and nullable dates parse', () {
    final e = Episode.fromJson({
      'id': 1,
      'season_id': 3,
      'anime_id': 5,
      'season_number': 1,
      'number': '12.5',
      'title': 'Fixture',
      'published_at': null,
    });
    expect(e.number, 12.5);
    expect(e.publishedAt, isNull);
  });
  test('only canonical official HTTPS embeds accepted', () {
    Json source(String provider, String url) => {
      'id': 1,
      'provider': provider,
      'embed_url': url,
    };
    expect(
      VideoSource.fromJson(
        source('youtube', 'https://www.youtube-nocookie.com/embed/abcdefghijk'),
      ).provider,
      'youtube',
    );
    expect(
      VideoSource.fromJson(
        source(
          'dailymotion',
          'https://geo.dailymotion.com/player/x123.html?video=x123',
        ),
      ).provider,
      'dailymotion',
    );
    for (final url in [
      'http://www.youtube-nocookie.com/embed/abcdefghijk',
      'https://www.youtube-nocookie.com.evil.example/embed/abcdefghijk',
      'https://evil@example.com/embed/abcdefghijk',
      'https://www.youtube-nocookie.com:123/embed/abcdefghijk',
    ]) {
      expect(
        () => VideoSource.fromJson(source('youtube', url)),
        throwsFormatException,
      );
    }
  });
  test('member and watch history shapes', () {
    final session = MemberSession.fromJson({
      'token': 'a' * 64,
      'token_type': 'Bearer',
      'expires_at': '2099-01-01T00:00:00Z',
      'user': {
        'id': 1,
        'name': 'Fixture',
        'email': 'test@example.com',
        'email_verified': false,
      },
    });
    expect(session.member.emailVerified, isFalse);
    expect(session.expired, isFalse);
    final entry = WatchEntry.fromJson({
      'episode_id': 1,
      'anime_id': 2,
      'anime_title': 'Fixture',
      'season_number': 1,
      'episode_number': 4,
      'position_seconds': 30,
      'duration_seconds': 60,
      'completed': false,
    });
    expect(entry.progress, 0.5);
  });
  test('notification count is top-level, not inside data', () {
    final inbox = NotificationInbox.fromJson({
      'data': [],
      'current_page': 1,
      'last_page': 1,
      'total': 0,
      'unread_count': 3,
    });
    expect(inbox.unreadCount, 3);
  });
}
