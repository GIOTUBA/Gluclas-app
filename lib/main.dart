import 'package:flutter/material.dart';
import 'package:gluclas_app/models/database.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/screens/intro.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = Preferences();
  await preferences.init();
  final AppDatabase database =
      await $FloorAppDatabase.databaseBuilder('database.db').build();
  //This creates a new DatabaseRepository from the AppDatabase instance just initialized
  final databaseRepository = DatabaseRepository(database: database);

  runApp(MultiProvider(
    providers: [
      Provider<Preferences>(
        create: (_) => preferences,
      ),
      ChangeNotifierProvider<DatabaseRepository>(
        create: (context) => databaseRepository,
      ),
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
    bool thereIsExperiment = prefs.getIsExperiment();
    String languageCode = prefs.getLanguageCode();
    // Widget initialRoute = thereIsExperiment ? Experiment() : HomePage();
    Widget initialRoute =
        languageCode == '' ? LanguageSelectionPage() : HomePage();

    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: GluclasAppThemeData.themeData,
      home: initialRoute,
      routes: <String, WidgetBuilder>{
        HomePage.routename: (context) => HomePage(),
      },
      navigatorKey: navigatorKey, // Setting a global key for navigator
    );
  }
}
