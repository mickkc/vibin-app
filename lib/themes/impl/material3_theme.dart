import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../base_color_scheme_provider.dart';
import '../text_theme.dart';

class Material3Theme extends BaseColorSchemeProvider {

  @override
  String getName(AppLocalizations lm) {
    return lm.settings_app_theme_material3_title;
  }

  @override
  List<Color> getAccentColors(Brightness brightness) {
    return const [
      Colors.red,
      Colors.pink,
      Colors.purple,
      Colors.deepPurple,
      Colors.indigo,
      Colors.blue,
      Colors.lightBlue,
      Colors.cyan,
      Colors.teal,
      Colors.green,
      Colors.lightGreen,
      Colors.lime,
      Colors.yellow,
      Colors.amber,
      Colors.orange,
      Colors.deepOrange,
    ];
  }

  @override
  ThemeData generateThemeData({required Color accentColor, required Brightness brightness}) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: accentColor,
        brightness: brightness,
      ),
      useMaterial3: true,
      fontFamily: TextThemes.defaultFontFamily,
      textTheme: TextThemes.defaultTextTheme,
      textButtonTheme: const TextButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      filledButtonTheme: const FilledButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      elevatedButtonTheme: const ElevatedButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(
        variant: StyleVariant.material3Expressive,
      ),
    );
  }
}