import 'package:material_ui/material_ui.dart';
import '../../../core/config/app_assets.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.width = 220, this.emblemOnly = false});
  final double width;
  final bool emblemOnly;

  @override
  Widget build(BuildContext context) => Image.asset(
    emblemOnly ? AppAssets.emblem : AppAssets.logo,
    width: width,
    fit: BoxFit.contain,
    semanticLabel: 'Donghua4All',
    errorBuilder: (_, error, stack) => Text(
      'Donghua4All',
      style: Theme.of(context).textTheme.titleLarge,
    ),
  );
}
