import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fyppakam/Wrappers/MobileWrapper.dart';
import 'package:get/get.dart';
import '../components/pakamText.dart';

class Mobilesplashscreen extends StatefulWidget {
  const Mobilesplashscreen({super.key});

  @override
  State<Mobilesplashscreen> createState() => _MobilesplashscreenState();
}

class _MobilesplashscreenState extends State<Mobilesplashscreen> {
  @override
  void initState() {
    super.initState();
   // precacheImage(AssetImage('assets/logo.png'), context);
    Timer(Duration(seconds: 5), () {
      Get.to(
            () => Mobilewrapper(),
        //transition: Transition.fadeIn,
        duration: Duration(milliseconds: 800),
      );
    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Hero(
                      tag: "logo",
                      child: Image.asset(
                        'assets/logo.png',
                        width: MediaQuery.of(context).size.width * 0.9,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ],
                ),
              ),
              //SizedBox(height: 30),
              Hero(
                tag: "pakAmText",
                child: pakAmText(
                  fontSize: 50,
                  letterspacing: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
