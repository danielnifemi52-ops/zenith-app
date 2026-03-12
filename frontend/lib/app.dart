import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenith/core/theme.dart';
import 'package:zenith/core/router.dart';

class ZenithApp extends ConsumerWidget {
  const ZenithApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Zenith',
      theme: ZenithTheme.dark,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
