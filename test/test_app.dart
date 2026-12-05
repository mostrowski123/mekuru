import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';
import 'package:mekuru/shared/utils/app_routes.dart';

Widget buildLocalizedTestApp({
  required Widget home,
  Locale? locale,
  ThemeData? theme,
  GlobalKey<NavigatorState>? navigatorKey,
  GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey,
}) {
  return MaterialApp(
    theme: theme,
    navigatorKey: navigatorKey,
    scaffoldMessengerKey: scaffoldMessengerKey,
    locale: locale,
    localeResolutionCallback: resolveSupportedAppLocale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
    // Opening a book pushes the reader by name, as in MekuruApp.
    onGenerateRoute: onGenerateAppRoute,
  );
}
