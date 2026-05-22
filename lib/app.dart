import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucaya_customer/core/router/app_router.dart';
import 'package:lucaya_customer/shared/theme/app_theme.dart';

class LucayaApp extends ConsumerWidget {
  const LucayaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title:               'LUCAYA',
      debugShowCheckedModeBanner: false,
      theme:               AppTheme.light,
      routerConfig:        router,
    );
  }
}
