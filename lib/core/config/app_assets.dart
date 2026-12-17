abstract final class AppAssets {
  static const brand = 'assets/branding';
  static const logo = '$brand/logo.png';
  static const emblem = '$brand/emblem.png';
  static String icon(String name) => '$brand/ui/$name.svg';
}
