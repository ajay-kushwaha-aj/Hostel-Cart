import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/config/app_settings_controller.dart';
import 'core/config/firebase_bootstrap.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.fromEnvironment();
});

final firebaseBootstrapProvider = Provider<FirebaseBootstrapResult>((ref) {
  return const FirebaseBootstrapResult(
    initialized: false,
    usingEmulators: false,
  );
});

class HostelCartApp extends ConsumerWidget {
  HostelCartApp({super.key});

  final _router = createAppRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(appConfigProvider);
    final themeMode = ref.watch(appSettingsProvider.select((s) => s.themeMode));

    return MaterialApp.router(
      title: config.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      // Avoid expensive full-tree ThemeData.lerp() frame drops on 120/144Hz devices.
      themeAnimationDuration: Duration.zero,
      routerConfig: _router,
    );
  }
}
