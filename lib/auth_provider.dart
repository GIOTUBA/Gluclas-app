import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Classe per creare un client autenticato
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

class DriveAuthProvider extends ChangeNotifier {
  drive.DriveApi? _driveApi;
  bool _isAuthenticated = false;

  drive.DriveApi? get driveApi => _driveApi;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> authenticate() async {
    final googleSignIn = GoogleSignIn(
      scopes: [drive.DriveApi.driveFileScope],
    );

    try {
      GoogleSignInAccount? account = await googleSignIn.signIn();
      if (account == null) {
        _isAuthenticated = false;
        notifyListeners();
        return;
      }

      // Ottieni le intestazioni di autenticazione
      final authHeaders = await account.authHeaders;
      final httpClient = GoogleAuthClient(authHeaders);

      // Inizializza l'API di Google Drive con il client autenticato
      _driveApi = drive.DriveApi(httpClient);
      _isAuthenticated = true;
      Fluttertoast.showToast(
          msg: 'Logged into Google Drive as ${account.email}',
          backgroundColor: Colors.green);
      notifyListeners();
    } catch (e) {
      _isAuthenticated = false;
      notifyListeners();
    }

    // Salva lo stato di autenticazione in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isAuthenticated', true);
  }

  Future<void> loadAuthentication() async {
    final prefs = await SharedPreferences.getInstance();
    bool wasAuthenticated = prefs.getBool('isAuthenticated') ?? false;

    if (wasAuthenticated) {
      try {
        // Prova a ri-autenticare l'utente
        await authenticate();
      } catch (e) {
        _isAuthenticated = false;
      }
    }
  }
}
