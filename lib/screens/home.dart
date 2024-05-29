import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/onboarding.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/screens/experiment_stopped.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_eng.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_ita.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';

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

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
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
                  HomeStrings.welcome,
                  style: TextStyle(
                    fontSize: GluclasAppThemeData.biggestFontSize -
                        2, // Font più grande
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
                    HomeStrings.appDescription,
                    style: TextStyle(
                      fontSize: GluclasAppThemeData.mediumFontSize,
                      color: GluclasAppThemeData.textColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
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
                            side: BorderSide(
                                color: GluclasAppThemeData.secondaryColor,
                                width: 4),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.add_circle_outline,
                                  color: GluclasAppThemeData.secondaryColor,
                                  size: 30),
                              SizedBox(width: 10),
                              Text(
                                HomeStrings.createNewExperiment,
                                style: TextStyle(
                                  color: GluclasAppThemeData.textColor,
                                  fontSize: GluclasAppThemeData.smallFontSize,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                                      onTap: () async {},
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
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (context) =>
                                                      Experiment()),
                                            );
                                          },
                                          child: Row(
                                            children: [
                                              Icon(Icons.refresh_outlined,
                                                  color: GluclasAppThemeData
                                                      .secondaryColor),
                                              SizedBox(width: 10),
                                              Text(
                                                HomeStrings.ongoingExperiment,
                                                style: TextStyle(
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
                                        onTap: () async {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (context) =>
                                                    ExperimentStopped()),
                                          );
                                        },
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
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                    builder: (context) =>
                                                        ExperimentStopped()),
                                              );
                                            },
                                            child: Row(
                                              children: [
                                                Icon(Icons.stop_circle_outlined,
                                                    color: GluclasAppThemeData
                                                        .fourthColor),
                                                SizedBox(width: 10),
                                                Text(
                                                  HomeStrings.stoppedExperiment,
                                                  style: TextStyle(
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
                                                    title: const Text(
                                                        HomeStrings
                                                            .confirmDeletion),
                                                    content: Text(HomeStrings
                                                        .confirmDeletionMessageWithID(
                                                            experimentID)),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop(false);
                                                        },
                                                        child: const Text(
                                                            HomeStrings.cancel),
                                                      ),
                                                      TextButton(
                                                        onPressed: () {
                                                          Navigator.of(context)
                                                              .pop(true);
                                                        },
                                                        child: const Text(
                                                            HomeStrings
                                                                .confirm),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );

                                              if (confirmDelete == true) {
                                                // Se l'utente ha confermato, elimina l'esperimento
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
                                                  msg: HomeStrings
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
                                                Icon(
                                                    Icons
                                                        .delete_forever_outlined,
                                                    color: GluclasAppThemeData
                                                        .fourthColor),
                                                SizedBox(width: 10),
                                                Text(
                                                  HomeStrings
                                                      .deleteStoppedExperiment,
                                                  style: TextStyle(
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
