import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../services/guide_api.dart';

class SessionController extends ChangeNotifier {
  static const _storage = FlutterSecureStorage();
  static const _key = 'guide_api_token';
  final api = GuideApi();

  bool loading = true;
  String? token;
  User? googleUser;
  bool get signedIn => token != null || googleUser != null;
  FirebaseAuth? _firebase;

  Future<void> restore() async {
    try {
      token = await _storage.read(key: _key);
    } on Exception {
      // The user can sign in again if secure storage is unavailable.
    }
    try {
      const appId = String.fromEnvironment('FIREBASE_APP_ID');
      const project = String.fromEnvironment('FIREBASE_PROJECT_ID');
      const key = String.fromEnvironment('FIREBASE_API_KEY');
      const sender = String.fromEnvironment('FIREBASE_SENDER_ID');
      if (appId.isNotEmpty &&
          project.isNotEmpty &&
          key.isNotEmpty &&
          sender.isNotEmpty) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: key,
            appId: appId,
            messagingSenderId: sender,
            projectId: project,
          ),
        );
      } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await Firebase.initializeApp();
      }
      if (Firebase.apps.isNotEmpty) {
        _firebase = FirebaseAuth.instance;
        googleUser = await _firebase!.authStateChanges().first;
      }
    } on Exception {
      // Email sign-in remains available on builds without Firebase configuration.
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    final accessToken = await api.login(email, password);
    await _storage.write(key: _key, value: accessToken);
    token = accessToken;
    notifyListeners();
  }

  Future<void> loginWithGoogle() async {
    final firebase = _firebase;
    if (firebase == null) {
      throw const GuideException(
        'Configure o Firebase para entrar com o Google.',
      );
    }
    if (kIsWeb) {
      googleUser = (await firebase.signInWithPopup(GoogleAuthProvider())).user;
    } else {
      const clientId = String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID');
      final google = GoogleSignIn(
        serverClientId: clientId.isEmpty ? null : clientId,
      );
      final account = await google.signIn();
      if (account == null) return;
      final auth = await account.authentication;
      googleUser = (await firebase.signInWithCredential(
        GoogleAuthProvider.credential(
          idToken: auth.idToken,
          accessToken: auth.accessToken,
        ),
      )).user;
    }
    notifyListeners();
  }

  Future<void> logout() async {
    if (token != null) await _storage.delete(key: _key);
    if (googleUser != null) {
      await _firebase!.signOut();
      if (!kIsWeb) {
        // Firebase controls the session even if clearing the account chooser fails.
        try {
          await GoogleSignIn().signOut();
        } on Exception {
          // The Firebase session has already ended.
        }
      }
    }
    token = null;
    googleUser = null;
    notifyListeners();
  }
}
