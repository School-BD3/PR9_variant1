import 'package:flutter/material.dart';
import 'screens/settings_screen.dart';
import 'services/preferences_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await PreferencesManager.instance.loadPreferences();
  } catch (error) {
    debugPrint('$error');
  }
  runApp(const PreferencesApp());
}

class PreferencesApp extends StatefulWidget {
  const PreferencesApp({super.key});
  @override
  State<PreferencesApp> createState() => _PreferencesAppState();
}

class _PreferencesAppState extends State<PreferencesApp> {
  ThemeMode _themeMode = ThemeMode.system;
  double _fontSize = 16;

  @override
  void initState() {
    super.initState();
    final value = PreferencesManager.instance.current;
    _themeMode = _parseTheme(value.themeMode);
    _fontSize = value.fontSize;
  }

  ThemeMode _parseTheme(String value) => switch (value) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  void _apply(String theme, double fontSize) {
    setState(() {
      _themeMode = _parseTheme(theme);
      _fontSize = fontSize;
    });
  }

  ThemeData _buildTheme(Brightness brightness) {
    final base = ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal, brightness: brightness);
    return base.copyWith(
      textTheme: base.textTheme.apply(fontSizeFactor: _fontSize / 16),
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      cardTheme: const CardThemeData(margin: EdgeInsets.symmetric(vertical: 6)),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Менеджер налаштувань',
    theme: _buildTheme(Brightness.light),
    darkTheme: _buildTheme(Brightness.dark),
    themeMode: _themeMode,
    home: SettingsScreen(onAppearanceChanged: _apply),
  );
}
