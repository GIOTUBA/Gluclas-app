import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';
import 'package:gluclas_app/models/entities/experiment_info.dart';
import 'package:gluclas_app/models/repository/database_repository.dart';
import 'package:gluclas_app/screens/experiment.dart';
import 'package:gluclas_app/shared_preferences.dart';

// This is the landing page, a transition page between the onboarding and the experiment

class LandingPage extends StatelessWidget {
  final String pzId;
  final String pzgender;
  final String typeofclamp;
  final int pzage;
  final int pzweight;
  final int pzheight;
  final String pzgroup;
  LandingPage(
      {required this.pzId,
      required this.pzgender,
      required this.typeofclamp,
      required this.pzage,
      required this.pzweight,
      required this.pzheight,
      required this.pzgroup});
  int counterID = 0;

  @override
  Widget build(BuildContext context) {
    var prefs = Provider.of<Preferences>(context, listen: false);
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);

    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Center(
        child: Consumer<DatabaseRepository>(builder: (context, dbr, child) {
          return FutureBuilder(
            future: dbr.findLastExperimentId(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                int id = snapshot.data!;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: Text(
                        isEnglish
                            ? LandingStringsEn.whenReady
                            : isItalian
                                ? LandingStringsIt.whenReady
                                : LandingStringsDe.whenReady,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: GluclasAppThemeData.bigFontSize),
                      ),
                    ),
                    const SizedBox(height: 120),
                    Center(
                      child: OutlinedButton(
                        onPressed: () {
                          id++;
                          Provider.of<DatabaseRepository>(context,
                                  listen: false)
                              .insertExperimentInfo(ExperimentInfo(
                                  id,
                                  pzId,
                                  pzgender,
                                  0,
                                  DateTime.now(),
                                  false,
                                  pzage,
                                  pzweight,
                                  pzheight,
                                  typeofclamp,
                                  pzgroup));

                          prefs.setIsFirstRun(true);
                          prefs.saveIsExperiment(true);
                          prefs.saveIdExperiment(id);
                          prefs.setSuggestionOn(false);
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const Experiment()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(20),
                        ),
                        child: const Icon(Icons.play_arrow,
                            size: 50,
                            color: GluclasAppThemeData.secondaryColor),
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Center(
                      child: Text(
                        isEnglish
                            ? LandingStringsEn.whenReady
                            : isItalian
                                ? LandingStringsIt.whenReady
                                : LandingStringsDe.whenReady,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: GluclasAppThemeData.bigFontSize),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: OutlinedButton(
                        onPressed: () {
                          counterID++;
                          Provider.of<DatabaseRepository>(context,
                                  listen: false)
                              .insertExperimentInfo(
                            ExperimentInfo(
                                counterID,
                                pzId,
                                pzgender,
                                0,
                                DateTime.now(),
                                false,
                                pzage,
                                pzweight,
                                pzheight,
                                typeofclamp,
                                pzgroup),
                          );

                          prefs.setIsFirstRun(true);
                          prefs.saveIsExperiment(true);
                          prefs.saveIdExperiment(counterID);
                          prefs.setSuggestionOn(false);

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) => Experiment()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(20),
                        ),
                        child: const Icon(Icons.play_arrow,
                            size: 50,
                            color: GluclasAppThemeData.secondaryColor),
                      ),
                    ),
                  ],
                );
              }
            },
          );
        }),
      ),
    );
  }
}
