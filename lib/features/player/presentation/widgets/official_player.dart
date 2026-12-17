import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../shared/widgets/buttons/app_button.dart';
import '../../../../shared/widgets/media/app_image.dart';
import '../../../catalog/domain/catalog_models.dart';
import '../../domain/player_policy.dart';

/// Exactly one platform WebView for the selected source. No script bridge,
/// hidden player, credential injection, download, or media proxy.
class OfficialPlayer extends StatefulWidget {
  const OfficialPlayer({super.key, required this.source, this.thumbnailUrl});
  final VideoSource source;
  final String? thumbnailUrl;
  @override
  State<OfficialPlayer> createState() => _OfficialPlayerState();
}

class _OfficialPlayerState extends State<OfficialPlayer>
    with WidgetsBindingObserver {
  WebViewController? _controller;
  bool _loading = true;
  bool _failed = false;
  int _generation = 0;
  Route<void>? _fullscreenRoute;
  VoidCallback? _hideNative;
  bool _suspended = false;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_supported) unawaited(_load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Prevent playback behind a pushed page. Native fullscreen owns the
    // active view and is the only exception.
    if (ModalRoute.isCurrentOf(context) == false &&
        _fullscreenRoute == null &&
        _controller != null) {
      _generation++;
      _controller = null;
      _suspended = true;
    }
  }

  @override
  void didUpdateWidget(covariant OfficialPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.source.embed != widget.source.embed && _supported) {
      _closeFullscreen();
      unawaited(_load());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _closeFullscreen();
      _generation++;
      if (mounted) {
        setState(() {
          _controller = null;
          _suspended = true;
        });
      }
    }
  }

  Future<void> _load() async {
    final generation = ++_generation;
    final source = widget.source;
    if (mounted) {
      setState(() {
        _loading = true;
        _failed = false;
        _suspended = false;
        _controller = null;
      });
    }
    try {
      final PlatformWebViewControllerCreationParams params =
          WebViewPlatform.instance is WebKitWebViewPlatform
          ? WebKitWebViewControllerCreationParams(
              allowsInlineMediaPlayback: true,
            )
          : const PlatformWebViewControllerCreationParams();
      final controller = WebViewController.fromPlatformCreationParams(
        params,
        onPermissionRequest: (request) => request.deny(),
      );
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(Colors.black);
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) =>
              PlayerPolicy.allows(
                source,
                request.url,
                mainFrame: request.isMainFrame,
              )
              ? NavigationDecision.navigate
              : NavigationDecision.prevent,
          onPageFinished: (_) {
            if (mounted && generation == _generation) {
              setState(() => _loading = false);
            }
          },
          onWebResourceError: (error) {
            if (mounted &&
                generation == _generation &&
                error.isForMainFrame == true) {
              setState(() {
                _failed = true;
                _loading = false;
              });
            }
          },
        ),
      );
      final platform = controller.platform;
      if (platform is AndroidWebViewController) {
        await platform.setMediaPlaybackRequiresUserGesture(true);
        await platform.setCustomWidgetCallbacks(
          onShowCustomWidget: (view, hide) =>
              _showFullscreen(view, hide, generation),
          onHideCustomWidget: () {
            if (generation == _generation) {
              _closeFullscreen(notifyNative: false);
            }
          },
        );
      }
      if (!mounted || generation != _generation) return;
      setState(() => _controller = controller);
      const appId = 'com.donghua4all.www';
      await controller.loadRequest(
        source.embed,
        headers: {
          if (source.provider == 'youtube') 'Referer': 'https://$appId',
        },
      );
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  void _showFullscreen(Widget view, VoidCallback hide, int generation) {
    if (!mounted || generation != _generation || _fullscreenRoute != null) {
      hide();
      return;
    }
    final navigator = Navigator.of(context, rootNavigator: true);
    final route = MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              view,
              Positioned(
                top: 8,
                right: 8,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Exit fullscreen',
                    icon: const Icon(
                      Icons.fullscreen_exit,
                      color: Colors.white,
                    ),
                    onPressed: _closeFullscreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    _fullscreenRoute = route;
    _hideNative = hide;
    unawaited(
      navigator.push(route).whenComplete(() {
        if (_fullscreenRoute == route) _closeFullscreen();
      }),
    );
  }

  void _closeFullscreen({bool notifyNative = true}) {
    final route = _fullscreenRoute;
    final hide = _hideNative;
    _fullscreenRoute = null;
    _hideNative = null;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
    if (notifyNative) hide?.call();
  }

  @override
  void dispose() {
    _generation++;
    WidgetsBinding.instance.removeObserver(this);
    final hide = _hideNative;
    _hideNative = null;
    _fullscreenRoute = null;
    hide?.call();
    _controller = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: AspectRatio(
        aspectRatio: AppSizes.videoRatio,
        child: ColoredBox(
          color: Colors.black,
          child: !_supported
              ? const Center(
                  child: Text(
                    'Embedded playback is available on Android and iOS.',
                  ),
                )
              : _suspended || _failed
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: AppButton(
                      label: _suspended ? 'Resume player' : 'Retry player',
                      onPressed: _load,
                    ),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    if (controller != null)
                      WebViewWidget(controller: controller),
                    if (_loading)
                      IgnorePointer(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            AppImage(
                              url: widget.thumbnailUrl,
                              aspectRatio: AppSizes.videoRatio,
                            ),
                            const ColoredBox(color: Colors.black54),
                            const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                                semanticsLabel: 'Loading video',
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
