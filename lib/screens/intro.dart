import 'package:flutter/material.dart';
import 'package:gluclas_app/language_provider.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:gluclas_app/widget/theme_data_and_strings/theme_data.dart';
import 'package:provider/provider.dart';

class LanguageSelectionPage extends StatelessWidget {
  static const routename = 'intro';
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    var prefs = Provider.of<Preferences>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: GluclasAppThemeData.primaryColor,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Choose Your Language',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: GluclasAppThemeData.textColor,
                ),
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async {
                  await languageProvider.setLanguage('en');
                  prefs.setIsLanguageSelected(true);

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    HomePage.routename,
                    (route) => false,
                  );
                },
                child: Text(
                  'English',
                  style: TextStyle(
                      fontSize: 18, color: GluclasAppThemeData.textColor),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  primary: GluclasAppThemeData.secondaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await languageProvider.setLanguage('it');
                  prefs.setIsLanguageSelected(true);

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    HomePage.routename,
                    (route) => false,
                  );
                },
                child: Text(
                  'Italiano',
                  style: TextStyle(
                      fontSize: 18, color: GluclasAppThemeData.textColor),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  primary: GluclasAppThemeData.secondaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  await languageProvider.setLanguage('de');
                  prefs.setIsLanguageSelected(true);

                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    HomePage.routename,
                    (route) => false,
                  );
                },
                child: Text(
                  'Deutsch',
                  style: TextStyle(
                      fontSize: 18, color: GluclasAppThemeData.textColor),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  primary: GluclasAppThemeData.secondaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
