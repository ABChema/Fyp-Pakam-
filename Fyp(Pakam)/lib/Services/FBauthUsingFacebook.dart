import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class FBauthUsingFacebook {
  Future<Map<String, dynamic>> signInWithFacebook() async {
    try {
      final LoginResult fbUser = await FacebookAuth.instance.login();

      if (fbUser.status != LoginStatus.success) {
        return {
          "message": "Sign in cancelled or failed: ${fbUser.status}",
          "credential": null,
        };
      }

      final OAuthCredential facebookCredential = FacebookAuthProvider.credential(
        fbUser.accessToken!.tokenString,
      );

      final UserCredential userCredential =
      await FirebaseAuth.instance.signInWithCredential(facebookCredential);

      return {
        "message": "success",
        "credential": userCredential,
      };
    } catch (e) {
      print(e.toString());
      return {
        "message": "Error: ${e.toString()}",
        "credential": null,
      };
    }
  }
  Future<void> signOut()async{
    await FacebookAuth.instance.logOut();
  }
}
