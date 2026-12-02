import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';

class InstructionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // screen dimensions
    final screenSize = MediaQuery.of(context).size;
    final screenWidth = screenSize.width;
    final screenHeight = screenSize.height;

    //
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    // Usa una funzione che seleziona la stringa corretta
    String getString(Function() en, Function() it, Function() de) {
      if (isEnglish) return en();
      if (isItalian) return it();
      if (isGerman) return de();
      return en(); // Default to English in case no match
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(getString(
            () => InstructionStringsEn.instructionsManual,
            () => InstructionStringsIt.instructionsManual,
            () => InstructionStringsDe.instructionsManual)),
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenHeight / 784 * 16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                getString(
                    () => InstructionStringsEn.doNotDelete,
                    () => InstructionStringsIt.doNotDelete,
                    () => InstructionStringsDe.doNotDelete),
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: screenHeight / 784 * 20),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionIntroduction,
                    () => InstructionStringsIt.sectionIntroduction,
                    () => InstructionStringsDe.sectionIntroduction,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.introductionContent,
                        () => InstructionStringsIt.introductionContent,
                        () => InstructionStringsDe.introductionContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionInstallation,
                    () => InstructionStringsIt.sectionInstallation,
                    () => InstructionStringsDe.sectionInstallation,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.installationContent,
                        () => InstructionStringsIt.installationContent,
                        () => InstructionStringsDe.installationContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionCreateExperiment,
                    () => InstructionStringsIt.sectionCreateExperiment,
                    () => InstructionStringsDe.sectionCreateExperiment,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.createExperimentContent,
                        () => InstructionStringsIt.createExperimentContent,
                        () => InstructionStringsDe.createExperimentContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionStartExperiment,
                    () => InstructionStringsIt.sectionStartExperiment,
                    () => InstructionStringsDe.sectionStartExperiment,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.startExperimentContent,
                        () => InstructionStringsIt.startExperimentContent,
                        () => InstructionStringsDe.startExperimentContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionEnterGlycemia,
                    () => InstructionStringsIt.sectionEnterGlycemia,
                    () => InstructionStringsDe.sectionEnterGlycemia,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.enterGlycemiaContent,
                        () => InstructionStringsIt.enterGlycemiaContent,
                        () => InstructionStringsDe.enterGlycemiaContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionEnterGlucose,
                    () => InstructionStringsIt.sectionEnterGlucose,
                    () => InstructionStringsDe.sectionEnterGlucose,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.enterGlucoseContent,
                        () => InstructionStringsIt.enterGlucoseContent,
                        () => InstructionStringsDe.enterGlucoseContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionOngoingStoppedExperiments,
                    () => InstructionStringsIt.sectionOngoingStoppedExperiments,
                    () => InstructionStringsDe.sectionOngoingStoppedExperiments,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn
                            .ongoingStoppedExperimentsContent,
                        () => InstructionStringsIt
                            .ongoingStoppedExperimentsContent,
                        () => InstructionStringsDe
                            .ongoingStoppedExperimentsContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionBestPractices,
                    () => InstructionStringsIt.sectionBestPractices,
                    () => InstructionStringsDe.sectionBestPractices,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.bestPracticesContent,
                        () => InstructionStringsIt.bestPracticesContent,
                        () => InstructionStringsDe.bestPracticesContent,
                      ),
                    ),
                  ),
                ],
              ),
              ExpansionTile(
                title: Text(
                  getString(
                    () => InstructionStringsEn.sectionAppendix,
                    () => InstructionStringsIt.sectionAppendix,
                    () => InstructionStringsDe.sectionAppendix,
                  ),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: screenWidth / 384 * 16.0),
                    child: Text(
                      getString(
                        () => InstructionStringsEn.appendixContent,
                        () => InstructionStringsIt.appendixContent,
                        () => InstructionStringsDe.appendixContent,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
