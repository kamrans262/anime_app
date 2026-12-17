import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const section = 48.0;
}

abstract final class AppRadius {
  static const small = 8.0;
  static const card = 12.0;
  static const dialog = 24.0;
  static const pill = 999.0;
}

abstract final class AppSizes {
  static const touch = 48.0;
  static const icon = 24.0;
  static const posterRatio = 2 / 3;
  static const videoRatio = 16 / 9;
  static const contentMax = 1200.0;
  static const formMax = 480.0;
}

abstract final class AppMotion {
  static const press = Duration(milliseconds: 120);
  static const selection = Duration(milliseconds: 200);
  static const standard = Duration(milliseconds: 250);
  static const tab = Duration(milliseconds: 280);
  static const page = Duration(milliseconds: 350);
  static const cinematic = Duration(milliseconds: 650);
  static const skeleton = Duration(milliseconds: 900);
  static const curve = Cubic(0.22, 1, 0.36, 1);
  static const settle = Curves.easeOutBack;

  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

abstract final class AppTypography {
  static const heading = 'Outfit';
  static const body = 'Inter';
  static TextTheme apply(TextTheme base) => base.copyWith(
    displayLarge: base.displayLarge?.copyWith(
      fontFamily: heading,
      fontWeight: FontWeight.w800,
    ),
    displayMedium: base.displayMedium?.copyWith(
      fontFamily: heading,
      fontWeight: FontWeight.w800,
    ),
    headlineLarge: base.headlineLarge?.copyWith(
      fontFamily: heading,
      fontWeight: FontWeight.w700,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontFamily: heading,
      fontWeight: FontWeight.w700,
    ),
    displaySmall: base.displaySmall?.copyWith(
      fontFamily: heading,
      fontWeight: FontWeight.w800,
    ),
    headlineSmall: base.headlineSmall?.copyWith(
      fontFamily: heading,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: base.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: base.titleMedium?.copyWith(
      fontFamily: heading,
      fontWeight: FontWeight.w600,
    ),
    bodyMedium: base.bodyMedium?.copyWith(height: 1.5),
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
  );
}
