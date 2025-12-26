import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FBauthUsingGoogle {
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return {
          "message": "Sign in cancelled",
          "credential": null,
        };
      }

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
      await FirebaseAuth.instance.signInWithCredential(credential);
      //userCredential.user?.displayName;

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
  Future<void>signOut()async{
    await GoogleSignIn().signOut();
  }
}
