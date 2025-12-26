import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Layouts/MobileLayout.dart';
import 'package:fyppakam/Pages/Mobile/MobileHome.dart';
import 'package:fyppakam/Services/FBauthUsingEmailPass.dart';
class Mobilewrapper  extends StatelessWidget {
  const Mobilewrapper ({super.key});

  @override
  Widget build(BuildContext context) {
    final auth=FBauthUsingEmailPass();
    User? user =auth.currentuser;
    if(user!=null){
      return Mobilehome();
    }
    else{
      return Mobilelayout();
    }
  }
}
