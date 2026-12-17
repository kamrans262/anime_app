import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/config/app_assets.dart';
import '../../../core/theme/app_tokens.dart';

enum BrandGlyph {
  home,
  explore,
  schedule,
  latest,
  library,
  profile,
  search,
  notifications,
  play,
  pause,
  heart,
  history,
  settings,
}

class BrandIcon extends StatelessWidget {
  const BrandIcon(
    this.glyph, {
    super.key,
    this.color,
    this.size = AppSizes.icon,
  });
  final BrandGlyph glyph;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => glyph == BrandGlyph.latest
      ? Icon(Icons.new_releases_outlined, size: size, color: color)
      : SvgPicture.asset(
          AppAssets.icon(glyph.name),
          width: size,
          height: size,
          colorFilter: ColorFilter.mode(
            color ??
                IconTheme.of(context).color ??
                Theme.of(context).colorScheme.onSurface,
            BlendMode.srcIn,
          ),
          excludeFromSemantics: true,
        );
}
