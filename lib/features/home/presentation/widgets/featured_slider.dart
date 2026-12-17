import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/media/app_image.dart';
import '../../../catalog/domain/catalog_models.dart';

class FeaturedSlider extends StatefulWidget {
  const FeaturedSlider({
    super.key,
    required this.seasons,
    this.recent = const [],
    this.autoPlay = true,
  });
  final List<Season> seasons;
  final List<Anime> recent;
  int get count => seasons.isNotEmpty ? seasons.length : recent.length;
  final bool autoPlay;
  @override
  State<FeaturedSlider> createState() => _FeaturedSliderState();
}

class _FeaturedSliderState extends State<FeaturedSlider>
    with WidgetsBindingObserver {
  final _controller = PageController();
  final _viewport = GlobalKey();
  Timer? _timer;
  int _index = 0;
  bool _foreground = true;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restart();
  }

  @override
  void didUpdateWidget(covariant FeaturedSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.count != oldWidget.count &&
        _index >= widget.count) {
      _index = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _controller.hasClients) _controller.jumpToPage(0);
      });
    }
    _restart();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _restart();
  }

  void _restart() {
    _timer?.cancel();
    if (!_foreground ||
        _paused ||
        !widget.autoPlay ||
        widget.count < 2 ||
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted ||
          !_controller.hasClients ||
          ModalRoute.of(context)?.isCurrent == false) {
        return;
      }
      final render = _viewport.currentContext?.findRenderObject();
      if (render is! RenderBox || !render.hasSize) return;
      final top = render.localToGlobal(Offset.zero).dy;
      final visible =
          top >= 0 &&
          top + render.size.height <= MediaQuery.sizeOf(context).height;
      if (visible && !_controller.position.isScrollingNotifier.value) {
        _move((_index + 1) % widget.count);
      }
    });
  }

  void _move(int next) {
    if (!_controller.hasClients || widget.count == 0) return;
    final duration = AppMotion.of(context, AppMotion.cinematic);
    if (duration == Duration.zero) {
      _controller.jumpToPage(next);
    } else {
      _controller.animateToPage(
        next,
        duration: duration,
        curve: AppMotion.curve,
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.count == 0) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context)
            .scale(1)
            .clamp(1.0, 3.0)
            .toDouble();
        final wide = constraints.maxWidth >= 600 && scale <= 1.3;
        final height = wide
            ? 360.0
            : constraints.maxWidth / AppSizes.videoRatio + 174 * scale;
        return Column(
          children: [
            SizedBox(
              key: _viewport,
              height: height,
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.count,
                onPageChanged: (value) {
                  setState(() => _index = value);
                  _restart();
                },
                itemBuilder: (context, index) =>
                    _FeaturedSlide(season: widget.seasons.isEmpty ? null : widget.seasons[index], anime: widget.seasons.isEmpty ? widget.recent[index] : null, wide: wide),
              ),
            ),
            if (widget.count > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous featured anime',
                    onPressed: () => _move(
                      (_index - 1 + widget.count) %
                          widget.count,
                    ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Flexible(
                    child: Text(
                      '${_index + 1} / ${widget.count}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next featured anime',
                    onPressed: () =>
                        _move((_index + 1) % widget.count),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  if (widget.autoPlay &&
                      !MediaQuery.disableAnimationsOf(context))
                    IconButton(
                      tooltip: _paused ? 'Resume slideshow' : 'Pause slideshow',
                      onPressed: () {
                        setState(() => _paused = !_paused);
                        _restart();
                      },
                      icon: Icon(_paused ? Icons.play_arrow : Icons.pause),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _FeaturedSlide extends StatelessWidget {
  const _FeaturedSlide({required this.season, required this.anime, required this.wide});
  final Season? season;
  final Anime? anime;
  final bool wide;
  @override
  Widget build(BuildContext context) {
    final artwork = AppImage(
      url: season?.bannerUrl?.isNotEmpty == true ? season!.bannerUrl : season?.posterUrl ?? anime?.posterUrl,
      aspectRatio: AppSizes.videoRatio,
    );
    final copy = Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            season == null ? 'RECENTLY ADDED' : 'FEATURED',
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: AppColors.gold),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            season?.title ?? anime!.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              AppButton(
                label: 'View details',
                icon: const Icon(Icons.info_outline, size: 18),
                onPressed: () => context.push(AppRoutes.anime(season?.animeId ?? anime!.id)),
              ),
              if (season?.latestEpisodeId != null)
                AppButton(
                  label: 'Latest episode',
                  variant: AppButtonVariant.secondary,
                  onPressed: () =>
                      context.push(AppRoutes.episode(season!.latestEpisodeId!)),
                ),
            ],
          ),
        ],
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: ColoredBox(
        color: AppColors.surface,
        child: wide
            ? Stack(
                fit: StackFit.expand,
                children: [
                  artwork,
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xF5111111),
                          Color(0xB0111111),
                          Color(0x00111111),
                        ],
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: copy,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  artwork,
                  Expanded(child: SingleChildScrollView(child: copy)),
                ],
              ),
      ),
    );
  }
}
