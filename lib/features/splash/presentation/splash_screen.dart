import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../shared/widgets/branding/brand_logo.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandLogo(
              width: (MediaQuery.sizeOf(context).width * 0.86)
                  .clamp(200.0, 440.0)
                  .toDouble(),
            ),
            const SizedBox(height: AppSpacing.xl),
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: 'Starting Donghua4All',
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
