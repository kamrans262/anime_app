import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../states/app_skeleton.dart';

/// Shared HTTPS artwork surface with bounded decoded image size.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.url,
    this.aspectRatio = AppSizes.posterRatio,
    this.semanticLabel,
  });
  final String? url;
  final double aspectRatio;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.card),
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final uri = Uri.tryParse(url ?? '');
          if (uri == null ||
              !uri.hasAuthority ||
              uri.host.isEmpty ||
              uri.userInfo.isNotEmpty ||
              uri.scheme != 'https') {
            return const _ImageFallback();
          }
          final width =
              (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                  .ceil();
          return Image.network(
            uri.toString(),
            fit: BoxFit.cover,
            cacheWidth: width.clamp(1, 1600).toInt(),
            semanticLabel: semanticLabel,
            frameBuilder: (context, child, frame, synchronous) {
              if (synchronous || MediaQuery.disableAnimationsOf(context)) {
                return frame == null ? AppSkeleton(aspectRatio: aspectRatio) : child;
              }
              return Stack(
                fit: StackFit.expand,
                children: [
                  AppSkeleton(aspectRatio: aspectRatio),
                  AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: AppMotion.standard,
                    curve: AppMotion.curve,
                    child: child,
                  ),
                ],
              );
            },
            errorBuilder: (_, error, stack) => const _ImageFallback(),
          );
        },
      ),
    ),
  );
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();
  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.elevatedSurface,
    child: Center(child: Icon(Icons.image_outlined, color: AppColors.muted)),
  );
}
