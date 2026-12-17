import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_theme.dart';
import '../features/diagnostics/presentation/foundation_screen.dart';

class DonghuaApp extends StatelessWidget {
  const DonghuaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
      home: const FoundationScreen(),
    );
  }
}
