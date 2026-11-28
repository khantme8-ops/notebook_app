import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/notebooks_provider.dart';
import 'providers/notes_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SettingsProvider settings = SettingsProvider();
  await settings.load();

  runApp(NotebookApp(settings: settings));
}

class NotebookApp extends StatelessWidget {
  const NotebookApp({super.key, required this.settings});

  final SettingsProvider settings;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<NotesProvider>(
          create: (_) => NotesProvider()..load(),
        ),
        ChangeNotifierProvider<NotebooksProvider>(
          create: (_) => NotebooksProvider()..load(),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (BuildContext context, SettingsProvider s, Widget? _) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: s.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
