import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/parcl_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/shell/screens/shell_screen.dart';

class ParclApp extends ConsumerWidget {
  const ParclApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Parcl',
      debugShowCheckedModeBanner: false,
      theme: ParclTheme.light(),
      darkTheme: ParclTheme.dark(),
      themeMode: themeMode,
      // Draw under clear system bars: the blurred bar reaches the top edge
      // and content scrolls behind the gesture area.
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        final icons = dark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: icons,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: icons,
            systemNavigationBarContrastEnforced: false,
          ),
          child: child!,
        );
      },
      home: const ShellScreen(),
    );
  }
}
