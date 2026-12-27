import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'routing/app_router.dart';
import 'theme/elsewhere_theme.dart';
import 'utilities/constants.dart';

class ElsewhereApp extends ConsumerWidget {
  const ElsewhereApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ElsewhereTheme.dark(),
      theme: ElsewhereTheme.dark(),
      routerConfig: router,
    );
  }
}
