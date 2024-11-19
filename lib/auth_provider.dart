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
  bool _messageShown =
      false; // Variabile per controllare se il messaggio è già stato mostrato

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

      final authHeaders = await account.authHeaders;
      final httpClient = GoogleAuthClient(authHeaders);

      _driveApi = drive.DriveApi(httpClient);
      _isAuthenticated = true;

      // Mostra il messaggio solo se non è stato già mostrato
      if (!_messageShown) {
        Fluttertoast.showToast(
            msg: 'Logged into Google Drive as ${account.email}',
            backgroundColor: Colors.green);
        _messageShown = true;
      }

      notifyListeners();
    } catch (e) {
      _isAuthenticated = false;
      notifyListeners();
    }

    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isAuthenticated', true);
    prefs.setBool(
        'messageShown', _messageShown); // Salva lo stato del messaggio
  }

  Future<void> loadAuthentication() async {
    final prefs = await SharedPreferences.getInstance();
    bool wasAuthenticated = prefs.getBool('isAuthenticated') ?? false;
    _messageShown = prefs.getBool('messageShown') ??
        false; // Recupera lo stato del messaggio

    if (wasAuthenticated) {
      try {
        await authenticate();
      } catch (e) {
        _isAuthenticated = false;
      }
    }
  }
}
