import 'package:flutter/material.dart';
import 'package:gluclas_app/screens/home.dart';
import 'package:gluclas_app/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageSelectionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Select Language')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: () => _setLanguage(context, 'en'),
              child: Text('English'),
            ),
            ElevatedButton(
              onPressed: () => _setLanguage(context, 'it'),
              child: Text('Italiano'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setLanguage(BuildContext context, String languageCode) async {
    var prefs = Provider.of<Preferences>(context, listen: false);
    prefs.setLanguageCode(languageCode);
    Navigator.pushNamedAndRemoveUntil(
      context,
      HomePage.routename,
      (route) => false, // Rimuovi tutte le route precedenti dallo stack
    );
  }
}
