import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Layouts/MobileLayout.dart';
import 'package:fyppakam/Pages/Mobile/ContactUsMobile.dart';
import 'package:fyppakam/Pages/Mobile/MobileAnalytics.dart';
import 'package:fyppakam/Pages/Mobile/mobileEmbedCode.dart';
import 'package:fyppakam/Pages/Mobile/HelpMobile.dart';
import 'package:fyppakam/Pages/Mobile/MobileHome.dart';
import 'package:fyppakam/Pages/Mobile/MobileLinkChecker.dart';
import 'package:fyppakam/Pages/Mobile/MobileLinkConverter.dart';
import 'package:fyppakam/Pages/Mobile/MobileShortner.dart';
import 'package:fyppakam/Pages/Mobile/MobileTelegram.dart';
import 'package:fyppakam/Pages/Mobile/MobileTextReplace.dart';
import 'package:fyppakam/Pages/Mobile/MobileWhatsApp.dart';
import 'package:fyppakam/Pages/Mobile/mobileShareLink.dart';
import 'package:fyppakam/Pages/Mobile/profileMobile.dart';
import 'package:fyppakam/Pages/Mobile/settingMobile.dart';
import 'package:fyppakam/Pages/Mobile/socialMobile.dart';
import 'package:fyppakam/Services/FBauthUsingEmailPass.dart';
import 'package:fyppakam/Services/FBauthUsingFacebook.dart';
import 'package:fyppakam/Services/FBauthUsingGoogle.dart';
import 'package:get/get.dart';

class customDrawerMobile extends StatefulWidget {
  const customDrawerMobile({super.key});

  @override
  State<customDrawerMobile> createState() => _customDrawerMobileState();
}

class _customDrawerMobileState extends State<customDrawerMobile> {
  bool isSocialExpanded = false;
  @override
  Widget build(BuildContext context) {
    double drawerHeight = MediaQuery.of(context).size.height * 0.15;
    final auth = FBauthUsingEmailPass();
    User? user = auth.currentuser;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          // Reduced DrawerHeader height
          Container(
            color: Colors.grey,
            // Set background color to grey
            height: drawerHeight,
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            // Add horizontal padding
            child: SafeArea(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [

                    Icon(CupertinoIcons.profile_circled, color: Colors.white),
                    // Profile icon
                    SizedBox(width: 16),
                    // Add spacing between icon and text
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Text(
                        user!.email.toString(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.home),
            title: Text(
              "Home",
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              Get.offAll(Mobilehome()); // Navigate to the Home screen
            },
          ),
          ListTile(
            leading: Icon(Icons.link),
            title: Text(
              'Link Converter',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Link Converter

              Get.to(MobileLinkConverter());
              print("Link Converter tapped");
            },
          ),

          ListTile(
            leading: Icon(CupertinoIcons.light_max),
            title: Text(
              'Embed Code',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              Get.to(Mobileembedcode());
              print("Embed Code tapped");
            },
          ),
          ListTile(
            leading: Icon(Icons.analytics),
            title: Text(
              'Analytics',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              Get.to(() =>MobileAnalytics());
              print("Mobile  Analytics tapped");
            },
          ),
          ExpansionTile(
            leading: Icon(Icons.people),
            title: Text(
              'Social',
              style: TextStyle(color: Color(0xFF43A121)),
            ),
            initiallyExpanded: false,
            onExpansionChanged: (expanded) {
              setState(() {
                isSocialExpanded = expanded;
              });
            },
            trailing: Icon(
              isSocialExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              color: Color(0xFF43A121),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 24.0),
                child: ListTile(
                  leading:Image.asset("assets/images/whatsappIcon.png"),
                  title: Text(
                    'WhatsApp',
                    style: TextStyle(color: Color(0xFF43A121)),
                  ),
                  onTap: () {
                    // Handle WhatsApp
                    print("WhatsApp tapped");
                    Get.to(Mobilewhatsapp());                       },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 24.0),
                child: ListTile(
                  leading:Image.asset("assets/images/telegramIcon.png"),
                  title: Text(
                    'Telegram',
                    style: TextStyle(color: Color(0xFF43A121)),
                  ),
                  onTap: () {
                    // Handle Telegram
                    print("Telegram tapped");
                    Get.to(Mobiletelegram());
                  },
                ),
              ),
            ],
          ),
          ListTile(
            leading: Icon(Icons.text_fields),
            title: Text(
              'Share Link',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Text Replacer

              Get.to(Mobilesharelink());
              print("Text ShareLink tapped");
            },
          ),

          ListTile(
            leading: Icon(Icons.short_text),
            title: Text(
              'Text Briefer',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Shortner

              Get.to(MobileShortner());
              print('Text Briefer is Tapped',);
            },
          ),
          ListTile(
            leading: Icon(Icons.text_fields),
            title: Text(
              'Text Replacer',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Text Replacer

              Get.to(Mobiletextreplace());
              print("Text Replacer tapped");
            },
          ),
          ListTile(
            leading: Icon(Icons.check_circle),
            title: Text(
              'Link Checker',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              Get.to(Mobilelinkchecker());
              print("Link Checker tapped");
            },
          ),
          ListTile(
            leading: Icon(Icons.settings),
            title: Text(
              'Settings',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Settings
              Get.to(settingMobile());
              print("Settings tapped");
            },
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text(
              'Profile',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Profile
              Get.to(profileMobile());
              print("Profile tapped");
            },
          ),
          ListTile(
            leading: Icon(Icons.contact_mail),
            title: Text(
              'Contact Us',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Contact Us
              Get.to(contactUsMobile());
              print("Contact Us tapped");
            },
          ),
          ListTile(
            leading: Icon(Icons.help),
            title: Text(
              'Help',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () {
              // Handle Help
              Get.to(helpMobile());
              print("Help tapped");
            },
          ),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text(
              'Logout',
              style: TextStyle(color: Color(0xFF43A121)), // Hex color #43A121
            ),
            onTap: () async {
              // Handle Logout
              await auth.signOut();
              await FBauthUsingGoogle().signOut();
              await FBauthUsingFacebook().signOut();
              Get.offAll(Mobilelayout());
                        },
          ),
        ],
      ),
    );
  }
}
