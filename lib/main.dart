import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/game_provider.dart';
import 'providers/progress_provider.dart';
import 'providers/settings_provider.dart';
import 'repositories/item_repository.dart';
import 'services/preferences_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferencesService = PreferencesService();
  final settingsProvider = SettingsProvider(preferencesService: preferencesService);
  final progressProvider = ProgressProvider(preferencesService: preferencesService);
  await settingsProvider.load();
  await progressProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => settingsProvider),
        ChangeNotifierProvider(create: (_) => progressProvider),
        ChangeNotifierProvider(
          create: (_) => GameProvider(
            itemRepository: ItemRepository(),
            settingsProvider: settingsProvider,
            progressProvider: progressProvider,
          ),
        ),
      ],
      child: const KiddoSorterApp(),
    ),
  );
}
