import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/config/app_assets.dart';

void bootstrap() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks([
      'Outfit',
    ], await rootBundle.loadString(AppAssets.outfitLicense));
    yield LicenseEntryWithLineBreaks([
      'Inter',
    ], await rootBundle.loadString(AppAssets.interLicense));
  });
  runApp(const ProviderScope(child: DonghuaApp()));
}
