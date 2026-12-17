abstract final class AppRoutes {
  static const home = '/home';
  static const latest = '/latest';
  static const explore = '/explore';
  static const schedule = '/schedule';
  static const library = '/library';
  static const saved = '/saved';
  static const accountLibrary = '/account-library';
  static const profile = '/profile';
  static const notifications = '/notifications';
  static const signIn = '/sign-in';
  static const startup = '/startup';
  static const diagnostics = '/diagnostics';

  static String anime(int id) => '/anime/$id';
  static String episode(int id) => '/episode/$id';

  /// Only known internal destinations may be used as return locations.
  static String safeDestination(String? raw) {
    final uri = Uri.tryParse(raw ?? '');
    if (uri == null ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.hasFragment ||
        uri.hasQuery) {
      return home;
    }
    if ({
      home,
      latest,
      explore,
      schedule,
      library,
      saved,
      accountLibrary,
      profile,
      notifications,
    }.contains(uri.path)) {
      return uri.path;
    }
    final match = RegExp(r'^/(anime|episode)/([1-9][0-9]*)$')
        .firstMatch(uri.path);
    if (match != null && int.tryParse(match.group(2)!) != null) return uri.path;
    return home;
  }

  /// Custom-scheme links are navigation-only, never a credential transport.
  static String platformDestination(Uri uri) {
    if (uri.scheme != 'donghua4all' ||
        uri.host != 'app' ||
        uri.userInfo.isNotEmpty ||
        uri.hasPort ||
        uri.hasQuery ||
        uri.hasFragment) {
      return home;
    }
    return safeDestination(uri.path);
  }

  static String loginFor(String destination) => Uri(
    path: signIn,
    queryParameters: {'next': safeDestination(destination)},
  ).toString();
  static String startupFor(String destination) => Uri(
    path: startup,
    queryParameters: {'next': safeDestination(destination)},
  ).toString();
}
