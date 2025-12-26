import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class FBauthUsingEmailPass {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  Future<String?> SingnUpUser(String email, String pass) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: pass);
      final user = _auth.currentUser;
   //   UserModel newuser = UserModel(email: email, password: pass);
      Map <String,dynamic>newUser={
        'email':email,
        'password':pass
      };
      await _firestore.collection("users").doc(user?.uid).set(newUser);

      return "Success";
    }on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Email format is invalid.';
        case 'weak-password':
          return 'Password is too weak.';
        default:
          return 'Error: ${e.message}';
      }
    } catch (e) {
      return "UnKnown Error Occur";
    }
  }

  User? get currentuser {
    return _auth.currentUser;
  }
  Future<String?> SignInUser(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return "Success";
    } on FirebaseAuthException catch (e) {
      // Return readable error message
      if (e.code == 'user-not-found') {
        return 'No user found for that email.';
      } else if (e.code == 'wrong-password') {
        return 'Wrong password provided.';
      } else {
        return 'Error: ${e.message}';
      }
    } catch (e) {
      return "Unknown error occurred";
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
