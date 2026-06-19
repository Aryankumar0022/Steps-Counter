import 'package:flutter/material.dart';

import '../core/widgets/app_scaffold.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/trends/presentation/trends_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) => AppScaffold(
    index: _index,
    onDestinationSelected: (index) => setState(() => _index = index),
    child: IndexedStack(
      index: _index,
      children: const [HomeScreen(), TrendsScreen(), SettingsScreen()],
    ),
  );
}
