import 'package:flutter/material.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/onboarding.dart';
// import 'package:provider/provider.dart';
// import 'package:gluclas_app/appProvider.dart';
// import 'package:gluclas_app/models/repository/databaseRepository.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/screens/experiment_stopped.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/widget/theme_data.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: Color.fromRGBO(245, 245, 220, 1.0),
      appBar: AppBar(backgroundColor: GluclasAppThemeData.primaryColor),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              flex: 1, // Espansione al primo quarto dello schermo
              child: Container(
                margin: const EdgeInsets.only(
                    top: 20, bottom: 10), // Aggiunto margine superiore
                // Spazio tra i widget
                child: Text(
                  'Welcome to Gluclas 2.0',
                  style: TextStyle(
                    fontSize:
                        GluclasAppThemeData.biggestFontSize, // Font più grande
                    fontWeight: FontWeight.bold,
                    color: GluclasAppThemeData.textColor,
                  ),
                ),
              ),
            ),
            // RIGA CONFERMA

            Expanded(
              flex: 1,
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: Center(
                  child: Text(
                    'The app that helps monitor BG levels in glucose clamps. Click down below to get started',
                    style: TextStyle(
                      fontSize: GluclasAppThemeData.mediumFontSize,
                      color: GluclasAppThemeData.textColor,
                      // Allinea il testo al centro
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            // SizedBox(height: 5),

            /* Divider(
              color: Colors.transparent,
              height: 20,
            ),*/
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
                            //ID EXPERIMENT

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => OnboardingPage()),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: GluclasAppThemeData
                                .tertiaryColor, // Colore del pulsante
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 15),
                            side: BorderSide(
                                color: GluclasAppThemeData.secondaryColor,
                                width: 4),
                            // Aggiungi altri stili desiderati
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.add_circle_outline,
                                  color: GluclasAppThemeData.secondaryColor,
                                  size: 30),
                              const // Sostituisci con l'icona desiderata
                              SizedBox(
                                  width:
                                      10), // Aggiungi spazio tra l'icona e il testo
                              Text(
                                ' Create new experiment',
                                style: TextStyle(
                                  color: GluclasAppThemeData
                                      .textColor, // Imposta il colore del testo su nero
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
                                          // icon: Icon(Icons.more_vert),
                                          offset: const Offset(0, 10),
                                          onSelected: (String choice) {
                                            // Provider.of<appProvider>(context,
                                            //         listen: false)
                                            //     .returnSelectedID(
                                            //         int.parse(choice));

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
                                              Icon(
                                                Icons.refresh_outlined,
                                                color: GluclasAppThemeData
                                                    .secondaryColor,
                                              ), // Sostituisci con l'icona desiderata
                                              const SizedBox(
                                                  width:
                                                      10), // Aggiungi spazio tra l'icona e il testo
                                              Text(
                                                ' Ongoing experiment ',
                                                style: TextStyle(
                                                  color: GluclasAppThemeData
                                                      .textColor, // Imposta il colore del testo su nero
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
                    /*Divider(
                      color: Colors.transparent,
                      height: 20,
                    ),*/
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
                                          // Logica quando il contenitore viene toccato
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
                                              // Provider.of<appProvider>(context,
                                              //         listen: false)
                                              //     .returnSelectedID(
                                              //         int.parse(choice));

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
                                                        .fourthColor), // Sostituisci con l'icona desiderata
                                                const SizedBox(
                                                    width:
                                                        10), // Aggiungi spazio tra l'icona e il testo
                                                Text(
                                                  ' Stopped experiment ',
                                                  style: TextStyle(
                                                    color: GluclasAppThemeData
                                                        .textColor, // Imposta il colore del testo su nero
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
                    /* Divider(
                      color: Colors.transparent,
                      height: 20,
                    ),*/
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
                                              onSelected:
                                                  (String choice) async {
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
                                                          'Confirm deletion'),
                                                      content: Text(
                                                          'Are you sure you want to delete Experiment $experimentID?'),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () {
                                                            Navigator.of(
                                                                    context)
                                                                .pop(false);
                                                          },
                                                          child: const Text(
                                                              'Cancel'),
                                                        ),
                                                        TextButton(
                                                          onPressed: () {
                                                            Navigator.of(
                                                                    context)
                                                                .pop(true);
                                                          },
                                                          child: const Text(
                                                              'Confirm'),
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
                                                    listen: false,
                                                  ).deleteStoppedExperiment(
                                                      experimentID);

                                                  setState(() {
                                                    stoppedExperimentIDs
                                                        .remove(experimentID);
                                                  });

                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Esperiment $experimentID has been deleted',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                              child: Row(
                                                children: [
                                                  Icon(
                                                      Icons
                                                          .delete_forever_outlined,
                                                      color: GluclasAppThemeData
                                                          .fourthColor), // Sostituisci con l'icona desiderata
                                                  SizedBox(
                                                      width:
                                                          10), // Aggiungi spazio tra l'icona e il testo
                                                  Text(
                                                    ' Delete Stopped experiment ',
                                                    style: TextStyle(
                                                      color: GluclasAppThemeData
                                                          .textColor, // Imposta il colore del testo su nero
                                                      fontSize:
                                                          GluclasAppThemeData
                                                              .smallFontSize,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            )
                                            // Mostra un widget vuoto se non ci sono esperimenti stoppati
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
                ))
          ],
        ),
      ),
    );
  }
}
