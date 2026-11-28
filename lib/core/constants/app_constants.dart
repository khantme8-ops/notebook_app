/// Global, app-wide constants.
class AppConstants {
  AppConstants._();

  static const String appName = 'Notebook';
  static const String dbName = 'notebook.db';
  static const int dbVersion = 1;

  /// Debounce used by the editor's autosave.
  static const Duration autosaveDebounce = Duration(milliseconds: 700);

  /// Palette used for note / notebook colour accents.
  static const List<int> noteColors = <int>[
    0xFFFDF6E3, // sand
    0xFFFFF1F0, // rose
    0xFFEFF6FF, // sky
    0xFFF0FDF4, // mint
    0xFFFAF5FF, // lilac
    0xFFFFFBEB, // amber
    0xFFF8FAFC, // slate
  ];

  static const List<String> noteColorNames = <String>[
    'Sand',
    'Rose',
    'Sky',
    'Mint',
    'Lilac',
    'Amber',
    'Slate',
  ];
}
