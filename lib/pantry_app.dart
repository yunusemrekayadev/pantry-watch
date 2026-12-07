import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/preferences.dart';
import 'core/theme.dart';
import 'features/pantry/presentation/inventory_page.dart';
import 'features/pantry/presentation/item_pages.dart';
import 'features/pantry/presentation/pantry_providers.dart';
import 'features/pantry/presentation/pantry_widgets.dart';
import 'features/pantry/presentation/settings_page.dart';
import 'l10n/app_localizations.dart';

class PantryApp extends ConsumerStatefulWidget {
  const PantryApp({super.key});

  @override
  ConsumerState<PantryApp> createState() => _PantryAppState();
}

class _PantryAppState extends ConsumerState<PantryApp>
    with WidgetsBindingObserver {
  final _router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const InventoryPage()),
      GoRoute(path: '/new', builder: (_, _) => const ItemForm()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
      GoRoute(
        path: '/item/:id',
        builder: (_, state) =>
            ItemRoute(id: int.tryParse(state.pathParameters['id']!)),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => ItemRoute(
              id: int.tryParse(state.pathParameters['id']!),
              editing: true,
            ),
          ),
        ],
      ),
    ],
    errorBuilder: (_, _) => const InventoryPage(),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.invalidate(todayProvider);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final preferences = ref.watch(preferencesProvider);
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.strings.appTitle,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      locale: Locale(preferences.language),
      theme: pantryTheme(Brightness.light),
      darkTheme: pantryTheme(Brightness.dark),
      themeMode: preferences.theme,
    );
  }
}
