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
    final languageProvider =
        Provider.of<LanguageProvider>(context, listen: false);
    final isEnglish = languageProvider.currentLanguage == 'en';
    final isItalian = languageProvider.currentLanguage == 'it';
    final isGerman = languageProvider.currentLanguage == 'de';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEnglish
            ? InstructionStringsEn.instructionsManual
            : isItalian
                ? InstructionStringsIt.instructionsManual
                : InstructionStringsDe.instructionsManual),
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEnglish
                    ? InstructionStringsEn.instructionsManual
                    : isItalian
                        ? InstructionStringsIt.instructionsManual
                        : InstructionStringsDe.instructionsManual,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                isEnglish
                    ? InstructionStringsEn.instructionsContent
                    : isItalian
                        ? InstructionStringsIt.instructionsContent
                        : InstructionStringsDe.instructionsContent,
                style: TextStyle(fontSize: 16),
              ),
              // Aggiungi qui il contenuto del manuale
            ],
          ),
        ),
      ),
    );
  }
}
