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
              // English button (enabled)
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
                  backgroundColor: GluclasAppThemeData.secondaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(height: 20),
              // Italian button (disabled)
              ElevatedButton(
                onPressed: null, // Disable the button
                child: Text(
                  'Italiano',
                  style: TextStyle(
                      fontSize: 18, color: GluclasAppThemeData.textColor),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  backgroundColor:
                      Colors.grey, // Set the disabled color to grey
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(height: 20),
              // German button (disabled)
              ElevatedButton(
                onPressed: null, // Disable the button
                child: Text(
                  'Deutsch',
                  style: TextStyle(
                      fontSize: 18, color: GluclasAppThemeData.textColor),
                ),
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  backgroundColor:
                      Colors.grey, // Set the disabled color to grey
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
