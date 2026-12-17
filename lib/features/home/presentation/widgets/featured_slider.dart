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
    if (widget.count != oldWidget.count && _index >= widget.count) {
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
    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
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
          top + render.size.height * 0.8 <= MediaQuery.sizeOf(context).height;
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
        final wide = constraints.maxWidth >= 600;
        final height = wide
            ? 360.0 + 40 * (scale - 1)
            : (constraints.maxWidth * 1.04).clamp(280.0, 430.0).toDouble() +
                  82 * (scale - 1);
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
                itemBuilder: (context, index) => AnimatedBuilder(
                  animation: _controller,
                  child: _FeaturedSlide(
                    season: widget.seasons.isEmpty
                        ? null
                        : widget.seasons[index],
                    anime: widget.seasons.isEmpty ? widget.recent[index] : null,
                  ),
                  builder: (context, child) {
                    if (MediaQuery.disableAnimationsOf(context)) return child!;
                    final offset =
                        (_controller.hasClients &&
                                _controller.position.haveDimensions
                            ? _controller.page ?? _index.toDouble()
                            : _index.toDouble()) -
                        index;
                    final distance = offset.abs().clamp(0.0, 1.0).toDouble();
                    return Transform.scale(
                      scale: 1 - distance * 0.055,
                      child: Opacity(
                        opacity: 1 - distance * 0.22,
                        child: Transform.translate(offset: Offset(offset.clamp(-1.0, 1.0).toDouble() * 12, 0), child: child),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (widget.count > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous featured anime',
                    onPressed: () =>
                        _move((_index - 1 + widget.count) % widget.count),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Wrap(
                          spacing: 5,
                          children: [
                            for (var i = 0; i < widget.count; i++)
                              AnimatedContainer(
                                duration: AppMotion.of(
                                  context,
                                  AppMotion.standard,
                                ),
                                width: i == _index ? 24 : 6,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: i == _index
                                      ? AppColors.highlight
                                      : AppColors.muted,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.pill,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_index + 1} / ${widget.count}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next featured anime',
                    onPressed: () => _move((_index + 1) % widget.count),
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
  const _FeaturedSlide({required this.season, required this.anime});
  final Season? season;
  final Anime? anime;
  @override
  Widget build(BuildContext context) {
    final title = season?.title ?? anime!.title;
    final destination = season?.latestEpisodeId != null
        ? AppRoutes.episode(season!.latestEpisodeId!)
        : AppRoutes.anime(season?.animeId ?? anime!.id);
    final artwork = season?.bannerUrl?.isNotEmpty == true
        ? season!.bannerUrl
        : season?.posterUrl ?? anime?.posterUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 1.025, end: 1.0),
            duration: AppMotion.of(context, AppMotion.cinematic),
            curve: AppMotion.curve,
            child: AppImage(url: artwork, aspectRatio: AppSizes.videoRatio),
            builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.30, 0.72, 1.0],
                colors: [
                  Color(0x22111111),
                  Color(0x00111111),
                  Color(0xC4111111),
                  Color(0xFF111111),
                ],
              ),
            ),
          ),
          Positioned(
            top: 14,
            left: 14,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                child: Text(
                  season == null ? 'RECENTLY ADDED' : 'FEATURED',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            height: 1.08,
                            shadows: const [
                              Shadow(blurRadius: 12, color: Colors.black),
                            ],
                          ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      season == null
                          ? (anime?.status ?? '')
                          : 'S${season!.number}  •  ${season!.status}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Watch now',
                      icon: const Icon(Icons.play_arrow_rounded, size: 22),
                      onPressed: () => context.push(destination),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
