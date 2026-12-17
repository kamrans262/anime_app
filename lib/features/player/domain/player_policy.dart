import '../../catalog/domain/catalog_models.dart';

/// Restrict main-frame navigation to the selected provider's original embed.
/// HTTPS subframes are provider-managed; no app credentials are ever injected.
abstract final class PlayerPolicy {
  static bool allows(
    VideoSource source,
    String raw, {
    required bool mainFrame,
  }) {
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort) {
      return false;
    }
    if (!mainFrame) return true;
    return uri.host == source.embed.host &&
        uri.path == source.embed.path &&
        (source.provider != 'dailymotion' ||
            source.embed.queryParameters['video'] ==
                uri.queryParameters['video']);
  }

  static String providerLabel(VideoSource source) => switch (source.provider) {
    'youtube' => 'YouTube',
    'dailymotion' => 'Dailymotion',
    'rumble' => 'Rumble',
    _ => source.provider,
  };

  static String label(VideoSource source) => [
    providerLabel(source),
    if (source.language?.trim().isNotEmpty == true) source.language!,
    if (source.quality?.trim().isNotEmpty == true) source.quality!,
  ].join(' · ');
}
