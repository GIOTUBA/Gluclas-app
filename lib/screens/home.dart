import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gluclas_app/auth_provider.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/models/entities/experiment_data.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/models/entities/note.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/language_selection.dart';
import 'package:gluclas_app/screens/onboarding.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/screens/experiment_stopped.dart';
import 'package:gluclas_app/screens/resume_experiment.dart';
import 'package:gluclas_app/screens/settings.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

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
  drive.DriveApi? _driveApi;
  bool isAuthenticated =
      false; // Variabile per tenere traccia dell'autenticazione

  // Variabile per selezionare la lingua

  @override
  void initState() {
    super.initState();
    requestStoragePermissionIfNeeded(); // Richiedi il permesso se non è già stato richiesto
    final driveAuthProvider =
        Provider.of<DriveAuthProvider>(context, listen: false);
    if (!driveAuthProvider.isAuthenticated) {
      driveAuthProvider.authenticate();
    }
  }

  Future<void> requestStoragePermissionIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    bool isPermissionRequested =
        prefs.getBool('isPermissionRequested') ?? false;

    if (!isPermissionRequested) {
      // Richiedi il permesso una sola volta
      if (!await Permission.manageExternalStorage.isGranted) {
        await Permission.manageExternalStorage.request();
      }
      await prefs.setBool('isPermissionRequested', true); // Salva lo stato
    }
  }

  Future<void> checkAndAuthenticateWithGoogle() async {
    final prefs = await SharedPreferences.getInstance();
    isAuthenticated = prefs.getBool('isAuthenticated') ?? false;

    if (!isAuthenticated) {
      // Se non è autenticato, esegui l'autenticazione
      await authenticateWithGoogle();
    }
  }

  Future<void> authenticateWithGoogle() async {
    final googleSignIn = GoogleSignIn(
      scopes: [drive.DriveApi.driveFileScope],
    );

    try {
      GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account == null) {
        // Mostra un messaggio di errore se l'utente ha annullato l'accesso
        Fluttertoast.showToast(
          msg: "Google Drive authentication failed.",
          toastLength: Toast.LENGTH_SHORT,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }

      // Ottieni le intestazioni di autenticazione
      final authHeaders = await account.authHeaders;

      // Crea un client autenticato
      final httpClient = GoogleAuthClient(authHeaders);

      // Inizializza l'API di Google Drive con il client autenticato
      drive.DriveApi driveApi = drive.DriveApi(httpClient);

      // Mostra un messaggio di conferma se l'autenticazione ha successo
      Fluttertoast.showToast(
        msg: "Successfully authenticated with Google Drive!",
        toastLength: Toast.LENGTH_SHORT,
        backgroundColor: Colors.green,
        textColor: Colors.white,
      );
      final prefs = await SharedPreferences.getInstance();
      prefs.setBool('isAuthenticated', true);

      // Salva l'oggetto DriveApi in modo che sia disponibile per altre pagine
      setState(() {
        _driveApi = driveApi;
      });
    } catch (e) {
      // Mostra un messaggio di errore se c'è un problema con l'autenticazione
      Fluttertoast.showToast(
        msg: "An error occurred during authentication: $e",
        toastLength: Toast.LENGTH_LONG,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    // print("screenWidth: $screenWidth");
    // print("screenHeight: $screenHeight");
    //

    // Seleziona la lingua in base alla variabile isItalian
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
        // actions: <Widget>[
        //   IconButton(
        //     icon: const Icon(Icons.settings),
        //     onPressed: () {
        //       Navigator.pushNamed(context, SettingsPage.routeName);
        //     },
        //   ),
        // ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              flex: 1, // Espansione al primo quarto dello schermo
              child: Container(
                margin: EdgeInsets.only(
                    top: screenHeight / 784 * 20,
                    bottom:
                        screenHeight / 784 * 10), // Aggiunto margine superiore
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
                margin: EdgeInsets.only(bottom: screenHeight / 784 * 10),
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
                            padding: EdgeInsets.symmetric(
                                horizontal: screenWidth / 784 * 20,
                                vertical: screenHeight / 784 * 15),
                            side: const BorderSide(
                                color: GluclasAppThemeData.secondaryColor,
                                width: 4),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.add_circle_outline,
                                  color: GluclasAppThemeData.secondaryColor,
                                  size: screenHeight / 784 * 30),
                              SizedBox(width: screenHeight / 784 * 10),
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
                                          width: screenHeight / 784 * 4),
                                    ),
                                    child: InkWell(
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: screenHeight / 784 * 15,
                                            vertical: screenHeight / 784 * 15),
                                        child: PopupMenuButton<String>(
                                          itemBuilder: (BuildContext context) {
                                            return ids.map((int id) {
                                              return PopupMenuItem<String>(
                                                value: id.toString(),
                                                child: Text('Exp $id'),
                                              );
                                            }).toList();
                                          },
                                          offset: Offset(
                                              0, screenHeight / 784 * 10),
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
                                              SizedBox(
                                                  width:
                                                      screenHeight / 784 * 10),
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
                                        borderRadius: BorderRadius.circular(
                                            screenHeight / 784 * 50.0),
                                        border: Border.all(
                                            color:
                                                GluclasAppThemeData.fourthColor,
                                            width: screenHeight / 784 * 4),
                                      ),
                                      child: InkWell(
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal:
                                                  screenHeight / 784 * 25,
                                              vertical:
                                                  screenHeight / 784 * 15),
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
                                                SizedBox(
                                                    width: screenHeight /
                                                        784 *
                                                        10),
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
                                            width: screenHeight / 784 * 4),
                                      ),
                                      child: InkWell(
                                        onTap: () async {},
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal:
                                                  screenHeight / 784 * 13,
                                              vertical:
                                                  screenHeight / 784 * 15),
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
                                                SizedBox(
                                                    width: screenHeight /
                                                        784 *
                                                        10),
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

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const ResumeExperimentPage()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth / 784 * 20,
                          vertical: screenHeight / 784 * 15,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.upload_file,
                              color: GluclasAppThemeData.textColor),
                          SizedBox(width: screenHeight / 784 * 10),
                          Text(
                            isEnglish
                                ? "Resume Experiment"
                                : isItalian
                                    ? "Riprendi Esperimento"
                                    : "Resume Experiment",
                            style: const TextStyle(
                              color: GluclasAppThemeData.textColor,
                              fontSize: GluclasAppThemeData.smallFontSize,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                )),
          ],
        ),
      ),
    );
  }
}

// Classe helper per creare un client autenticato
class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}
