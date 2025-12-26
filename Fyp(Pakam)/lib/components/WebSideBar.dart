import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Pages/web/WebContactus.dart';
import 'package:fyppakam/Pages/web/WebCodeEmbed.dart';
import 'package:fyppakam/Pages/web/WebHome.dart';
import 'package:fyppakam/Pages/web/WebLinkChecker.dart';
import 'package:fyppakam/Pages/web/WebLinkConvert.dart';
import 'package:fyppakam/Pages/web/WebLinkShare.dart';
import 'package:fyppakam/Pages/web/WebProfile.dart';
import 'package:fyppakam/Pages/web/WebSetting.dart';
import 'package:fyppakam/Pages/web/WebShortner.dart';
import 'package:fyppakam/Pages/web/WebTextRepalcer.dart';
import 'package:fyppakam/Pages/web/Webhelp.dart';
import 'package:fyppakam/Pages/web/webAnalytics.dart';
import 'package:fyppakam/Pages/web/webTelegram.dart';
import 'package:fyppakam/Pages/web/webWhatsApp.dart';
import 'package:get/get.dart';
import '../Layouts/webLayout.dart';
import '../Services/FBauthUsingEmailPass.dart';
import 'package:icon_icons/icon_icons.dart';
class Websidebar extends StatefulWidget {
  const Websidebar({super.key});

  @override
  State<Websidebar> createState() => _WebsidebarState();
}

class _WebsidebarState extends State<Websidebar> {
  bool isSocialExpanded = false;
  //double drawerHeight = 0.08;
  @override
  Widget build(BuildContext context) {
    final auth = FBauthUsingEmailPass();
    User? user = auth.currentuser;
    double drawerHeight  = MediaQuery.of(context).size.height * 0.08;
    return Container(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadiusDirectional.circular(10),
              color: Colors.grey,
            ),
            height: drawerHeight,
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Icon(CupertinoIcons.profile_circled, color: Colors.white),
                  SizedBox(width: 16),
                  Text(
                    user!.email.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListView(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.home),
                title: Text(
                  "Home",
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.offAll(Webhome());
                },
              ),
              ListTile(
                leading: Icon(Icons.link),
                title: Text(
                  'Link Converter',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Weblinkconvert());
                  print("Link Converter tapped");
                },
              ),
              ListTile(
                leading: Icon(CupertinoIcons.light_max),
                title: Text(
                  'Embed Code',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Webcodeembed());
                  print("Embed code tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.analytics),
                title: Text(
                  'Analytics',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Webanalytics());
                  print("Analytics tapped");
                },
              ),
              // Social menu with dropdown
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
                         Get.to(Webwhatsapp());                       },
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
                        Get.to(Webtelegram());
                      },
                    ),
                  ),
                ],
              ),
              ListTile(
                leading: Icon(Icons.text_fields),
                title: Text(
                  'Share Link',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Weblinkshare());
                  print("Share link is tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.short_text),
                title: Text(
                  'Text Briefer',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Webshortner());
                  print("Shortner tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.text_fields),
                title: Text(
                  'Text Replacer',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Webtextrepalcer());
                  print("Text Replacer tapped");
                },
              ),

              ListTile(
                leading: Icon(Icons.check_circle),
                title: Text(
                  'Link Checker',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Weblinkchecker());
                  print("Link Checker tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.settings),
                title: Text(
                  'Affiliate Settings',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Websetting());
                  print("Settings tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.person),
                title: Text(
                  'Profile',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Webprofile());
                  print("Profile tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.contact_mail),
                title: Text(
                  'Contact Us',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Webcontactus());
                  print("Contact Us tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.help),
                title: Text(
                  'Help',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () {
                  Get.to(Webhelp());
                  print("Help tapped");
                },
              ),
              ListTile(
                leading: Icon(Icons.logout),
                title: Text(
                  'Logout',
                  style: TextStyle(color: Color(0xFF43A121)),
                ),
                onTap: () async {
                  await auth.signOut();
                  Get.offAll(WebLayot());
                  print("Logout tapped");
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}