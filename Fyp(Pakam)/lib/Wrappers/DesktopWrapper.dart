import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Layouts/desktopLayout.dart';
import 'package:fyppakam/Pages/Desktop/DesktopHome.dart';

import '../Services/FBauthUsingEmailPass.dart';
class Desktopwrapper extends StatelessWidget {
  const Desktopwrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth=FBauthUsingEmailPass();
    User? user =auth.currentuser;
    if(user!=null){
      return Desktophome();
    }
    else{
      return DesktopLayout();
    }
  }

}
