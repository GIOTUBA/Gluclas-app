import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/language_selection.dart';
import 'package:gluclas_app/screens/onboarding.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/screens/experiment_stopped.dart';
import 'package:gluclas_app/screens/settings.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

// This is the homepage of the app, where the user can create a new experiment, access ongoing experiments, access stopped experiments and delete stopped experiments

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);
  static const routename = 'home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int idExp = 0;
  bool thereIsExperiment = false;
  List<int> stoppedExperimentIDs =
      []; // Nuovo stato per gli esperimenti stoppati

  // Variabile per selezionare la lingua

  @override
  Widget build(BuildContext context) {
    // Seleziona la lingua in base alla variabile isItalian
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, SettingsPage.routeName);
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              flex: 1, // Espansione al primo quarto dello schermo
              child: Container(
                margin: const EdgeInsets.only(
                    top: 20, bottom: 10), // Aggiunto margine superiore
                child: Text(
                  isEnglish
                      ? HomeStringsEn.welcome
                      : isItalian
                          ? HomeStringsIt.welcome
                          : HomeStringsDe.welcome,
                  textAlign:
                      TextAlign.center, // Aggiunge l'allineamento centrale
                  style: const TextStyle(
                    fontSize: GluclasAppThemeData.biggestFontSize -
                        3, // Font più grande
                    fontWeight: FontWeight.bold,
                    color: GluclasAppThemeData.textColor,
                  ),
                ),
              ),
            ),

            Expanded(
              flex: 1,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: Center(
                  child: Text(
                    isEnglish
                        ? HomeStringsEn.appDescription
                        : isItalian
                            ? HomeStringsIt.appDescription
                            : HomeStringsDe.appDescription,
                    style: const TextStyle(
                      fontSize: GluclasAppThemeData.mediumFontSize,
                      color: GluclasAppThemeData.textColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            // BUTTON TO CREATE NEW EXPERIMENT

            Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => OnboardingPage()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: GluclasAppThemeData.tertiaryColor,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 15),
                            side: const BorderSide(
                                color: GluclasAppThemeData.secondaryColor,
                                width: 4),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.add_circle_outline,
                                  color: GluclasAppThemeData.secondaryColor,
                                  size: 30),
                              const SizedBox(width: 10),
                              Text(
                                isEnglish
                                    ? HomeStringsEn.createNewExperiment
                                    : isItalian
                                        ? HomeStringsIt.createNewExperiment
                                        : HomeStringsDe.createNewExperiment,
                                style: const TextStyle(
                                  color: GluclasAppThemeData.textColor,
                                  fontSize: GluclasAppThemeData.smallFontSize,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // BUTTON TO ACCESS THE ONGOING EXPERIMENTS

                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Consumer<DatabaseRepository>(
                          builder: (context, dbr, child) {
                        return FutureBuilder(
                            future: dbr.getActiveExperimentIDs(),
                            builder: (context, snapshot) {
                              if (snapshot.hasData) {
                                List<int> ids = snapshot.data!;
                                if (ids.isNotEmpty) {
                                  return Ink(
                                    decoration: BoxDecoration(
                                      color: GluclasAppThemeData.tertiaryColor,
                                      borderRadius: BorderRadius.circular(40.0),
                                      border: Border.all(
                                          color: GluclasAppThemeData
                                              .secondaryColor,
                                          width: 4),
                                    ),
                                    child: InkWell(
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 15, vertical: 15),
                                        child: PopupMenuButton<String>(
                                          itemBuilder: (BuildContext context) {
                                            return ids.map((int id) {
                                              return PopupMenuItem<String>(
                                                value: id.toString(),
                                                child: Text('Exp $id'),
                                              );
                                            }).toList();
                                          },
                                          offset: const Offset(0, 10),
                                          onSelected: (String choice) {
                                            var prefs =
                                                Provider.of<Preferences>(
                                                    context,
                                                    listen: false);
                                            prefs.saveIdExperiment(
                                                int.parse(choice));
                                            prefs.saveIsExperiment(true);
                                            Navigator.pushNamedAndRemoveUntil(
                                              context,
                                              Experiment.routename,
                                              (route) =>
                                                  false, // Rimuovi tutte le route precedenti dallo stack
                                            );
                                          },
                                          child: Row(
                                            children: [
                                              const Icon(Icons.refresh_outlined,
                                                  color: GluclasAppThemeData
                                                      .secondaryColor),
                                              const SizedBox(width: 10),
                                              Text(
                                                isEnglish
                                                    ? HomeStringsEn
                                                        .ongoingExperiment
                                                    : isItalian
                                                        ? HomeStringsIt
                                                            .ongoingExperiment
                                                        : HomeStringsDe
                                                            .ongoingExperiment,
                                                style: const TextStyle(
                                                  color: GluclasAppThemeData
                                                      .textColor,
                                                  fontSize: GluclasAppThemeData
                                                      .smallFontSize,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                } else {
                                  return Container();
                                }
                              } else {
                                return const CircularProgressIndicator();
                              }
                            });
                      })
                    ]),

                    // BUTTON TO ACCESS THE STOPPED EXPERIMENTS

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Consumer<DatabaseRepository>(
                          builder: (context, dbr, child) {
                            return FutureBuilder(
                              future: dbr.getStoppedExperimentIDs(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  List<int> ids = snapshot.data!;
                                  if (ids.isNotEmpty) {
                                    return Ink(
                                      decoration: BoxDecoration(
                                        color:
                                            GluclasAppThemeData.tertiaryColor,
                                        borderRadius:
                                            BorderRadius.circular(50.0),
                                        border: Border.all(
                                            color:
                                                GluclasAppThemeData.fourthColor,
                                            width: 4),
                                      ),
                                      child: InkWell(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 25, vertical: 15),
                                          child: PopupMenuButton<String>(
                                            itemBuilder:
                                                (BuildContext context) {
                                              return ids.map((int id) {
                                                return PopupMenuItem<String>(
                                                  value: id.toString(),
                                                  child: Text('Exp $id'),
                                                );
                                              }).toList();
                                            },
                                            onSelected: (String choice) {
                                              var prefs =
                                                  Provider.of<Preferences>(
                                                      context,
                                                      listen: false);
                                              prefs.saveIdExperiment(
                                                  int.parse(choice));
                                              Navigator.pushNamedAndRemoveUntil(
                                                context,
                                                ExperimentStopped.routename,
                                                (route) =>
                                                    false, // Rimuovi tutte le route precedenti dallo stack
                                              );
                                            },
                                            child: Row(
                                              children: [
                                                const Icon(
                                                    Icons.stop_circle_outlined,
                                                    color: GluclasAppThemeData
                                                        .fourthColor),
                                                const SizedBox(width: 10),
                                                Text(
                                                  isEnglish
                                                      ? HomeStringsEn
                                                          .stoppedExperiment
                                                      : isItalian
                                                          ? HomeStringsIt
                                                              .stoppedExperiment
                                                          : HomeStringsDe
                                                              .stoppedExperiment,
                                                  style: const TextStyle(
                                                    color: GluclasAppThemeData
                                                        .textColor,
                                                    fontSize:
                                                        GluclasAppThemeData
                                                            .smallFontSize,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  } else {
                                    return Container();
                                  }
                                } else {
                                  return const CircularProgressIndicator();
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),

                    // BUTTON TO DELETE STOPPED EXPERIMENTS

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Consumer<DatabaseRepository>(
                          builder: (context, dbr, child) {
                            return FutureBuilder(
                              future: dbr.getStoppedExperimentIDs(),
                              builder: (context, snapshot) {
                                if (snapshot.hasData) {
                                  stoppedExperimentIDs =
                                      snapshot.data!; // Aggiorna la lista
                                  if (stoppedExperimentIDs.isNotEmpty) {
                                    return Ink(
                                      decoration: BoxDecoration(
                                        color:
                                            GluclasAppThemeData.tertiaryColor,
                                        borderRadius:
                                            BorderRadius.circular(50.0),
                                        border: Border.all(
                                            color:
                                                GluclasAppThemeData.fourthColor,
                                            width: 4),
                                      ),
                                      child: InkWell(
                                        onTap: () async {},
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 13, vertical: 15),
                                          child: PopupMenuButton<String>(
                                            itemBuilder:
                                                (BuildContext context) {
                                              return stoppedExperimentIDs
                                                  .map((int id) {
                                                return PopupMenuItem<String>(
                                                  value: id.toString(),
                                                  child: Text('Exp $id'),
                                                );
                                              }).toList();
                                            },
                                            onSelected: (String choice) async {
                                              int experimentID =
                                                  int.parse(choice);

                                              // Mostra una finestra di dialogo di conferma
                                              bool confirmDelete =
                                                  await showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    title: Text(
                                                      isEnglish
                                                          ? HomeStringsEn
                                                              .confirmDeletion
                                                          : isItalian
                                                              ? HomeStringsIt
                                                                  .confirmDeletion
                                                              : HomeStringsDe
                                                                  .confirmDeletion,
                                                    ),
                                                    content: Text(
                                                      isEnglish
                                                          ? HomeStringsEn
                                                              .confirmDeletionMessageWithID(
                                                                  experimentID)
                                                          : isItalian
                                                              ? HomeStringsIt
                                                                  .confirmDeletionMessageWithID(
                                                                      experimentID)
                                                              : HomeStringsDe
                                                                  .confirmDeletionMessageWithID(
                                                                      experimentID),
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop(false);
                                                        },
                                                        child: Text(isEnglish
                                                            ? HomeStringsEn
                                                                .cancel
                                                            : isItalian
                                                                ? HomeStringsIt
                                                                    .cancel
                                                                : HomeStringsDe
                                                                    .cancel),
                                                      ),
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop(true);
                                                        },
                                                        child: Text(isEnglish
                                                            ? HomeStringsEn
                                                                .confirm
                                                            : isItalian
                                                                ? HomeStringsIt
                                                                    .confirm
                                                                : HomeStringsDe
                                                                    .confirmDeletion),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );

                                              if (confirmDelete == true) {
                                                // Se l'utente ha confermato, elimina l'esperimento
                                                // ignore: use_build_context_synchronously
                                                await Provider.of<
                                                            DatabaseRepository>(
                                                        context,
                                                        listen: false)
                                                    .deleteStoppedExperiment(
                                                        experimentID);

                                                setState(() {
                                                  stoppedExperimentIDs
                                                      .remove(experimentID);
                                                });

                                                Fluttertoast.showToast(
                                                  msg: isEnglish
                                                      ? HomeStringsEn
                                                          .experimentDeleted(
                                                              experimentID)
                                                      : HomeStringsIt
                                                          .experimentDeleted(
                                                              experimentID),
                                                  toastLength:
                                                      Toast.LENGTH_SHORT,
                                                  timeInSecForIosWeb: 1,
                                                  backgroundColor:
                                                      GluclasAppThemeData
                                                          .errorColor,
                                                  textColor: GluclasAppThemeData
                                                      .tertiaryColor,
                                                  fontSize: GluclasAppThemeData
                                                      .smallFontSize,
                                                );
                                              }
                                            },
                                            child: Row(
                                              children: [
                                                const Icon(
                                                    Icons
                                                        .delete_forever_outlined,
                                                    color: GluclasAppThemeData
                                                        .fourthColor),
                                                const SizedBox(width: 10),
                                                Text(
                                                  isEnglish
                                                      ? HomeStringsEn
                                                          .deleteStoppedExperiment
                                                      : isItalian
                                                          ? HomeStringsIt
                                                              .deleteStoppedExperiment
                                                          : HomeStringsDe
                                                              .deleteStoppedExperiment,
                                                  style: const TextStyle(
                                                    color: GluclasAppThemeData
                                                        .textColor,
                                                    fontSize:
                                                        GluclasAppThemeData
                                                            .smallFontSize,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  } else {
                                    return Container();
                                  }
                                } else {
                                  return const CircularProgressIndicator();
                                }
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                )),
          ],
        ),
      ),
    );
  }
}
