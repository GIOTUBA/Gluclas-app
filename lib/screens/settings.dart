import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/screens/instruction.dart';
import 'package:gluclas_app/screens/language_selection.dart';
import 'package:gluclas_app/theme_modifier.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_de.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_en.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/strings_it.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  static const String routeName =
      '/settings'; // Definiamo un route per la navigazione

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
            ? SettingsStringsEn.settings
            : isItalian
                ? SettingsStringsIt.settings
                : SettingsStringsDe.settings),
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              title: Text(isEnglish
                  ? SettingsStringsEn.selectLanguage
                  : isItalian
                      ? SettingsStringsIt.selectLanguage
                      : SettingsStringsDe.selectLanguage),
              leading: Icon(Icons.language),
              onTap: () {
                Navigator.pushNamed(context, LanguageSelectionPage.routename);
              },
            ),
            ListTile(
              title: Text(isEnglish
                  ? SettingsStringsEn.instructions
                  : isItalian
                      ? SettingsStringsIt.instructions
                      : SettingsStringsDe.instructions),
              leading: Icon(Icons.book),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => InstructionPage()),
                );
              },
            ),
            // // Aggiungo la possibilità di cambiare il tema
            // Consumer<ThemeNotifier>(
            //   builder: (context, themeNotifier, child) {
            //     return SwitchListTile(
            //       title: Text(isEnglish
            //           ? 'Dark Theme'
            //           : isItalian
            //               ? 'Tema Scuro'
            //               : 'Dunkles Thema'),
            //       secondary: Icon(Icons.brightness_6),
            //       value: themeNotifier.isDarkTheme,
            //       onChanged: (bool value) {
            //         themeNotifier.setDarkTheme(value);
            //       },
            //     );
            //   },
            // ),
          ],
        ),
      ),
    );
  }
}
