import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Pages/web/WebHome.dart';
import 'package:fyppakam/Pages/web/WebLogin.dart';
import 'package:fyppakam/Pages/web/webSignUpPage.dart';
class Webwrapper extends StatelessWidget {
  bool? isCLickedLogin;
  bool?isClickedSignup;
   Webwrapper({super.key, this.isCLickedLogin,this.isClickedSignup});
  @override
  Widget build(BuildContext context) {

    FirebaseAuth auth=FirebaseAuth.instance;
    User? user=auth.currentUser;
    if(user!=null){
      return Webhome();

    }
    else if(isClickedSignup==true) {
      return Websignuppage();
    }
    else if(isCLickedLogin==true){
      return Weblogin();
    }
    else {
      return Text("Error");
    }
  }
}
