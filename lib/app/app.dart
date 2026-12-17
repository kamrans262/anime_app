import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/notifications/application/push_registration.dart';
import '../features/notifications/data/firebase_push_client.dart';
import 'router/app_routes.dart';
import 'router/app_router.dart';

class DonghuaApp extends ConsumerWidget {
  const DonghuaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    if (FirebasePushClient.enabled) {
      final scope = ref.watch(memberScopeProvider);
      if (scope != null) {
        ref.watch(pushRegistrationProvider(scope));
      }
      ref.listen(pushOpenProvider, (_, _) {
        if (ref.read(memberScopeProvider) != null) {
          router.go(AppRoutes.notifications);
        }
      });
    }
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: router,
    );
  }
}
