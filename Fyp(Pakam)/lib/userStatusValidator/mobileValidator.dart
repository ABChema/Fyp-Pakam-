import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/IntroScreens/introScreenForMobile.dart';
import 'package:fyppakam/Pages/Mobile/MobileHome.dart';

import '../../Services/DartService/dartServerCotrollers.dart';
class Mobilevalidator extends StatelessWidget {
   Mobilevalidator({super.key});
  final User? user = FirebaseAuth.instance.currentUser;

  Future<bool> checkUserStatus() async {
    if (user == null) return false;
    return await Dartservercotrollers().getUserStatus(user!.uid);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: checkUserStatus(),
      builder: (context, snapshot) {
        // While waiting for the future to complete
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // On error
        if (snapshot.hasError || !snapshot.hasData || user == null) {
          return IntroScreenForMobile();
        }

        // Navigate to appropriate screen based on result
        return snapshot.data! ? Mobilehome() : IntroScreenForMobile();
      },
    );
  }
}
