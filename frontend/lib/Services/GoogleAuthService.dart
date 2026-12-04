import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:myapp/Services/AuthService.dart';
import 'package:url_launcher/url_launcher.dart';

class GoogleAuthService {
  static const webClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');

  static bool get isConfigured => webClientId.isNotEmpty;

  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb ? webClientId : null,
    serverClientId: kIsWeb ? null : webClientId,
    scopes: ["email", "profile", "openid"],
  );

  static Stream<GoogleSignInAccount?> get onCurrentUserChanged {
    return _googleSignIn.onCurrentUserChanged;
  }

  static Future<void> prepareWebSignIn() async {
    if (kIsWeb) {
      await _googleSignIn.signInSilently();
    }
  }

  static Future<void> clearSelectedAccount() async {
    if (!isConfigured) return;

    try {
      await _googleSignIn.disconnect();
    } catch (_) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {}
    }
  }

  static Future<void> redirectToBackend() async {
    if (!isConfigured) {
      throw ApiException('Google sign-in is unavailable in this build.');
    }
    final uri = Uri.parse("${AuthService.baseUrl}/auth/google");
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.platformDefault,
      webOnlyWindowName: "_self",
    );

    if (!launched) {
      throw Exception("Failed to open Google login");
    }
  }

  static Future<String> getGoogleIdToken() async {
    if (kIsWeb) {
      return getCurrentGoogleIdToken();
    }

    await clearSelectedAccount();
    final account = await _googleSignIn.signIn();
    if (account == null) {
      throw Exception("Google login cancelled");
    }

    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception("Failed to get Google ID token");
    }

    return idToken;
  }

  static Future<String> getCurrentGoogleIdToken() async {
    final account = _googleSignIn.currentUser;
    if (account == null) {
      throw Exception("Please use the Google button first");
    }

    return getGoogleIdTokenFromAccount(account);
  }

  static Future<String> getGoogleIdTokenFromAccount(
    GoogleSignInAccount account,
  ) async {
    final auth = await account.authentication;
    final idToken = auth.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception("Failed to get Google ID token");
    }

    return idToken;
  }
}
