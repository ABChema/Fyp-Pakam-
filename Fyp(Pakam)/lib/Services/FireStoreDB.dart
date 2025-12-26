import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fyppakam/Model/User_model.dart';

class Firestoredb {
  final FirebaseFirestore _firestore=FirebaseFirestore.instance;
  User? user=FirebaseAuth.instance.currentUser;
  Future<void>createUserData(UserModel newUser)async{
    await _firestore.collection("users").doc(user?.uid).set(newUser.toMap());
  }
}