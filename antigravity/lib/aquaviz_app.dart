import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'presentation/settings/settings_provider.dart';

class AquaVizApp extends ConsumerWidget {
  const AquaVizApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    final themeState = ref.watch(themeNotifierProvider);
    final settingsState = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: 'AquaViz',
      theme: AppTheme.getTheme(themeState.themeType, false),
      darkTheme: AppTheme.getTheme(themeState.themeType, true),
      themeMode: themeState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: settingsState.locale,
      supportedLocales: kSupportedAppLanguages
          .map((option) => option.locale)
          .toList(growable: false),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(settingsState.textSize.scaleFactor),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
