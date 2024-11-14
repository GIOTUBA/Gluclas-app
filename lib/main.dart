import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gluclas_app/auth_provider.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/models/database.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/screens/experiment_stopped.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/screens/language_selection.dart';
import 'package:gluclas_app/screens/settings.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/theme_modifier.dart';
import 'package:googleapis/servicemanagement/v1.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = Preferences();
  await preferences.init();

  final AppDatabase database =
      await $FloorAppDatabase.databaseBuilder('database.db').build();

  final databaseRepository = DatabaseRepository(database: database);

  // Initialize LanguageProvider and load the saved language
  final languageProvider = LanguageProvider();
  await languageProvider.loadLanguage();

  runApp(MultiProvider(
    providers: [
      Provider<Preferences>(
        create: (_) => preferences,
      ),
      ChangeNotifierProvider<DatabaseRepository>(
        create: (context) => databaseRepository,
      ),
      ChangeNotifierProvider(
        create: (_) => languageProvider,
      ),
      ChangeNotifierProvider(
        create: (_) => ThemeNotifier(), // Aggiungi il ThemeNotifier
      ),
      ChangeNotifierProvider(create: (_) => DriveAuthProvider()),
    ],
    child: GluclasApp(),
  ));
}

class GluclasApp extends StatelessWidget {
  const GluclasApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    var languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    // var themeNotifier =
    //     Provider.of<ThemeNotifier>(context); // Accedi al ThemeNotifie
    bool thereIsExperiment = prefs.getIsExperiment();
    bool languageBool = prefs.getIsLanguageSelected();
    languageBool = true;
    // Widget initialRoute = thereIsExperiment ? Experiment() : HomePage();
    Widget initialRoute;
    if (!languageBool) {
      initialRoute = LanguageSelectionPage();
    } else if (thereIsExperiment) {
      initialRoute = Experiment();
    } else {
      initialRoute = HomePage();
    }

    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: GluclasAppThemeData.themeData, // Tema chiaro
      home: initialRoute,
      routes: <String, WidgetBuilder>{
        HomePage.routename: (context) => HomePage(),
        LanguageSelectionPage.routename: (context) => LanguageSelectionPage(),
        ExperimentStopped.routename: (context) => ExperimentStopped(),
        Experiment.routename: (context) => Experiment(),
        SettingsPage.routeName: (context) => SettingsPage(),
      },
      locale: Locale(languageProvider.currentLanguage),
      navigatorKey: navigatorKey, // Setting a global key for navigator
    );
  }
}
