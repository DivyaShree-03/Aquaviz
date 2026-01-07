import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

class AquaVizApp extends ConsumerWidget {
  const AquaVizApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeState = ref.watch(themeNotifierProvider);

    return MaterialApp.router(
      title: 'AquaViz',
      theme: AppTheme.getTheme(themeState.themeType, false),
      darkTheme: AppTheme.getTheme(themeState.themeType, true),
      themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
