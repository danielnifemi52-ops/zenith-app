import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/supabase.dart';
import 'package:zenith/app.dart';
import 'package:zenith/features/focus/focus_service.dart';
import 'package:window_manager/window_manager.dart';
import 'dart:io';

import 'package:zenith/services/offline_sync_service.dart';
import 'package:zenith/services/persistence/cache_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  await CacheService.instance.init();
  OfflineSyncService.instance.init();
  await FocusService.instance.init();
  if (Platform.isWindows) {
    await windowManager.ensureInitialized();
  }
  runApp(const ProviderScope(child: ZenithApp()));
}
