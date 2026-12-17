import 'package:anime_app/features/catalog/domain/catalog_models.dart';
import 'package:anime_app/features/player/domain/player_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('player navigation cannot leave the selected approved embed', () {
    final source = VideoSource.fromJson({
      'id': 1,
      'provider': 'youtube',
      'embed_url': 'https://www.youtube-nocookie.com/embed/abcdefghijk',
    });
    expect(
      PlayerPolicy.allows(source, source.embed.toString(), mainFrame: true),
      isTrue,
    );
    for (final url in [
      'http://www.youtube-nocookie.com/embed/abcdefghijk',
      'https://www.youtube-nocookie.com.evil.example/embed/abcdefghijk',
      'https://www.youtube-nocookie.com/embed/zzzzzzzzzzz',
      'https://www.youtube-nocookie.com:123/embed/abcdefghijk',
      'javascript:alert(1)',
      'intent://anything',
      'file:///etc/passwd',
    ]) {
      expect(
        PlayerPolicy.allows(source, url, mainFrame: true),
        isFalse,
        reason: url,
      );
    }
    expect(
      PlayerPolicy.allows(
        source,
        'https://www.youtube.com/watch?v=abcdefghijk',
        mainFrame: true,
      ),
      isFalse,
    );
  });
  test('Dailymotion geo player cannot switch to a different video', () {
    final source = VideoSource.fromJson({
      'id': 1,
      'provider': 'dailymotion',
      'embed_url': 'https://geo.dailymotion.com/player/x123.html?video=x456',
      'quality': 'HD',
    });
    expect(
      PlayerPolicy.allows(source, source.embed.toString(), mainFrame: true),
      isTrue,
    );
    expect(
      PlayerPolicy.allows(
        source,
        'https://geo.dailymotion.com/player/x123.html?video=x999',
        mainFrame: true,
      ),
      isFalse,
    );
    expect(PlayerPolicy.label(source), 'Dailymotion · HD');
  });
}
