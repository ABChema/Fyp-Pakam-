import 'dart:async';

import 'package:flutter/material.dart';
import 'package:fyppakam/Wrappers/DesktopWrapper.dart';
import 'package:get/get.dart';

import '../components/pakamText.dart';

class Desktopsplashscreen extends StatefulWidget {
  const Desktopsplashscreen({super.key});

  @override
  State<Desktopsplashscreen> createState() => _DesktopsplashscreenState();
}

class _DesktopsplashscreenState extends State<Desktopsplashscreen> {
  @override
  void initState() {
    super.initState();

    Timer(Duration(seconds: 5), () {
      Get.to(
        () => Desktopwrapper(),
        //transition: Transition.fadeIn,
        duration: Duration(milliseconds: 800),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // First section (Logo)
            SizedBox(
              height:
                  MediaQuery.of(context).size.height * 0.6, // 2/3 of the screen
              child: Center(
                child: Hero(
                  tag: "logo",
                  child: Image.asset(
                    'assets/logo.png',
                    width: MediaQuery.of(context).size.width * 0.3,
                  ),
                ),
              ),
            ),
            Hero(
                tag: "pakamtext",
                child: pakAmText(
                  fontSize: 50,
                  letterspacing: 20.0,
                  fontWeight: FontWeight.w900,
                )),
            // Second section (Text, Buttons, Checkbox)
          ],
        ),
      ),
    );
  }
}
