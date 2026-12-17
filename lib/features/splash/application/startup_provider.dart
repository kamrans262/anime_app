import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_controller.dart';

/// Public browsing never waits indefinitely for session restoration.
final startupProvider = FutureProvider<void>((ref) async {
  try {
    await ref.read(authProvider.future).timeout(const Duration(seconds: 3));
  } catch (_) {
    // Auth owns its error state. Public browsing remains available.
  }
}, retry: (_, error) => null);
