import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bankai_basketball/app/router.dart';
import 'package:bankai_basketball/core/constants/app_strings.dart';
import 'package:bankai_basketball/core/theme/app_theme.dart';
import 'package:bankai_basketball/features/profile/providers/profile_providers.dart';

/// Root application widget for BANKAI BASKETBALL.
class BankaiApp extends ConsumerWidget {
  const BankaiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
