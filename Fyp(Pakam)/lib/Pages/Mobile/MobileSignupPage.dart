import 'package:flutter/material.dart';
import 'package:fyppakam/IntroScreens/introScreenForMobile.dart';
import 'package:fyppakam/Pages/Mobile/MobileLogin.dart';
import 'package:fyppakam/components/pakamText.dart';
import 'package:fyppakam/userStatusValidator/mobileValidator.dart';
import 'package:get/get.dart';
import '../../Controller/PsswordController.dart';
import '../../Services/FBauthUsingEmailPass.dart';
import '../../Services/FBauthUsingFacebook.dart';
import '../../Services/FBauthUsingGoogle.dart';
import '../../components/CustomButton.dart';
import '../../components/CustomButtonWithImage.dart';
import '../../components/CustomTextField.dart';
import '../../components/PasswordField.dart';
class Mobilesignuppage extends StatelessWidget {
  Mobilesignuppage({super.key});

  TextEditingController etEmail = TextEditingController();
  TextEditingController etPassword = TextEditingController();
  TextEditingController etPhone = TextEditingController();
  TextEditingController etConfirmPassword = TextEditingController();
  final PasswordController passController= Get.put(PasswordController(),tag: "pass");
  final PasswordController ConfirmpassController= Get.put(PasswordController(),tag:"cPass");

  final auth =FBauthUsingEmailPass();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: pakAmText(fontSize: 30, letterspacing: 10,fontWeight: FontWeight.w900),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset('assets/images/mLoginimage.png'),
                SizedBox(height: 15),
                Text(
                  "Welcome",
                  style: TextStyle(
                    letterSpacing: 2,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Already have an account ? ",
                      style: TextStyle(fontSize: 16, color: Colors.black),
                    ),
                    InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => MobileLoginPage()),
                        );
                      },
                      child: Text(
                        "Login",
                        style: TextStyle(
                          color: Colors.blue[800],
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                CustomButtonWithImage(
                  name: "Continue with Facebook",
                  path: 'assets/images/facebook_logo.png',
                  onPressed: () async {
                    Map<String, dynamic> result =
                    await FBauthUsingFacebook().signInWithFacebook();
                    if (result['message'].toString() == "success") {
                      Get.snackbar("Welcome",
                          "Hello Welcome ${result['credential'].user?.displayName} and ${result['credential'].user?.email}, ",
                          backgroundColor: Colors.green,
                          colorText: Colors.white);
                      Get.offAll(Mobilevalidator());
                    } else {
                      Get.snackbar("Error", "${result['message']}",
                          backgroundColor: Colors.red, colorText: Colors.white);
                    }
                  },
                ),
                SizedBox(
                  height: 5,
                ),
                CustomButtonWithImage(
                  name: "Continue with Google",
                  path: "assets/images/google_logo.png",
                  onPressed: () async {
                    Map<String, dynamic>? result =
                    await FBauthUsingGoogle().signInWithGoogle();
                    if (result['message'].toString() == "success") {
                      Get.snackbar("Welcome",
                          "Hello Welcome ${result['credential'].user?.displayName} and ${result['credential'].user?.email}, ",
                          backgroundColor: Colors.green,
                          colorText: Colors.white);
                      Get.offAll(Mobilevalidator());
                    } else {
                      Get.snackbar("Error", "${result['message']}",
                          backgroundColor: Colors.red,
                          colorText: Colors.white);
                    }
                  },
                ),
                Row(
                  spacing: 10,
                  children: [
                    Expanded(
                      child: Divider(
                        color: Colors.black, // Line color
                        thickness: 2, // Line thickness
                        // Left spacing
                        // Right spacing
                      ),
                    ),
                    Text("OR"),
                    Expanded(
                      child: Divider(
                        color: Colors.black, // Line color
                        thickness: 2, // Line thickness
                        // Left spacing
                        // Right spacing
                      ),
                    ),
                  ],
                ),
                Customtextfield(
                  label: "Enter Email",
                  keyboardType: TextInputType.emailAddress,
                  controller: etEmail,
                ),
                SizedBox(
                  height: 5,
                ),
                Customtextfield(
                  label: "Enter Phone",
                  keyboardType: TextInputType.emailAddress,
                  controller: etPhone,
                ),
                SizedBox(
                  height: 5,
                ),
                Passwordfield(controller: etPassword, label: "Enter Passwords",passController: passController,),
                SizedBox(
                  height: 5,
                ),
                Passwordfield(controller: etConfirmPassword, label: "Enter Confirm Passwords",passController: ConfirmpassController,),
                SizedBox(
                  height: 10,
                ),
                GestureDetector(
                  child: Text("Forgot Password?",style: TextStyle(fontWeight: FontWeight.w500),),
                  onTap: () {},
                ),
                SizedBox(
                  height: 10,
                ),
                Custombutton(label: "SignUp",radius: 20, onPressed:()async{
                  if (etEmail.text.isEmpty || etPhone.text.isEmpty || etPassword.text.isEmpty || etConfirmPassword.text.isEmpty) {
                    Get.snackbar("Error", "Please fill all the fields",
                      backgroundColor: Colors.red, colorText: Colors.white,);
                  } else if (etPassword.text != etConfirmPassword.text) {
                    Get.snackbar("Error", "Passwords do not match",
                        backgroundColor: Colors.red, colorText: Colors.white);
                  } else {
                    // Proceed with signup
                    String ?result= await auth.SingnUpUser(etEmail.text, etPassword.text,);
                    if(result.toString()=="Success"){
                      Get.offAll(IntroScreenForMobile());
                    }
                  }

                  // Login logic here
                },)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
