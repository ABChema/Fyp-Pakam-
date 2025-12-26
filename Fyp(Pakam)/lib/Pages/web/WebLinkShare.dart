import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:get/get.dart';
import 'package:icon_icons/icon_icons.dart';

import '../../Controller/StatsController.dart';
import '../../Controller/SwitchController.dart';
import '../../components/CustomButton.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/WebSideBar.dart';
import '../../components/customContainer.dart';

class Weblinkshare extends StatefulWidget {
   Weblinkshare({super.key});

  @override
  State<Weblinkshare> createState() => _WeblinkshareState();
}

class _WeblinkshareState extends State<Weblinkshare> {
   User? user=FirebaseAuth.instance.currentUser;

   final SwitchController whatsappswitchcontroller =
   Get.put(SwitchController(), tag: "whatsapp-switch");

   final SwitchController telegramswitchcontroller =
   Get.put(SwitchController(), tag: "telegram-switch");

   final detailController = TextEditingController();

   final linkController = TextEditingController();
   final shareLinkController=Get.put(Statscontroller(),tag: "shareLink");

   @override
  void initState() {
    super.initState();
    getCount();
  }
   void getCount()async{
     final res=await Dartservercotrollers().getCountsStats(user!.uid,);
     if(res!=null){
       int count=0;
       print(res);
/*;       for(var data in res){

         if(data.containsKey("action")&&data["action"]=="shareLink"){
           print(data["count"]);
           count=data["count"];
         }
       }*/
       count=res['shareLink']??0;
       print("count print$count");
       shareLinkController.count.value=count;
       setState(() {

       });

     }
   }



   @override
  Widget build(BuildContext context) {


    return Scaffold(
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        // Adding margin for the main
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AppBar
            DesktopandWebappbarwidget(),
            SizedBox(height: 20), // Space between AppBar and main content

            // Row to split Sidebar and Content
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Sidebar with scrollable content
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      padding: EdgeInsets.only(
                        left: 5,
                        right: 5,
                        top: 10,
                      ),
                      margin: EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1)),
                      child: SingleChildScrollView(
                        child: Websidebar(),
                      ),
                    ),
                  ),
                  SizedBox(width: 20),
                  // Space between Sidebar and Content

                  // Right Content wrapped in SingleChildScrollView for vertical scrolling
                  Expanded(
                    flex: 8,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      margin: EdgeInsets.only(bottom: 5),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1)),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        // Allows vertical scrolling
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DesktopandWebappbarintrowidget(),
                            // Intro section for the right content
                            SizedBox(height: 20),
                            // Space between intro and custom containers
                            Row(
                              spacing: 5,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                    flex: 6,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.start,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                       Obx(() {
                                         return  Row(
                                           spacing: 10,
                                           children: [
                                             customContainer(
                                               color: Color(0xFFB1EEBC),
                                               text: "Total use counts",
                                               count: shareLinkController.getShareLink().toString(),
                                               imagePath:
                                               "assets/images/linkIcon.png",
                                               isDesktop: true,
                                               height: MediaQuery.of(context)
                                                   .size
                                                   .height *
                                                   0.25,
                                               width: MediaQuery.of(context)
                                                   .size
                                                   .width *
                                                   0.15,
                                             ),
                                             customContainer(
                                               color: Color(0xFFEAA982),
                                               text: "Remaining Count",
                                               count: "${100-shareLinkController.getShareLink()}",
                                               imagePath:
                                               "assets/images/shortnerIcon.png",
                                               height: MediaQuery.of(context)
                                                   .size
                                                   .height *
                                                   0.25,
                                               width: MediaQuery.of(context)
                                                   .size
                                                   .width *
                                                   0.15,
                                               isDesktop: true,
                                             ),
                                           ],
                                         );
                                       },),
                                        SizedBox(
                                          height: 20,
                                        ),
                                        Text(
                                          "Enter Message",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.4,
                                          child: TextField(
                                            minLines: 2,
                                            maxLines: 10,
                                            keyboardType:
                                                TextInputType.multiline,
                                            textInputAction:
                                                TextInputAction.newline,
                                            controller: detailController,
                                            decoration: InputDecoration(
                                              hintText: "Your message goes here...",
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                      vertical: 12,
                                                      horizontal: 16),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Text(
                                          "Enter link ",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.4,
                                          child: TextField(
                                            minLines: 2,
                                            maxLines: 10,
                                            //readOnly: true,
                                            keyboardType:
                                                TextInputType.multiline,
                                            textInputAction:
                                                TextInputAction.newline,
                                            controller: linkController,

                                            decoration: InputDecoration(
                                              hintText: "https://example.com",
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              contentPadding:
                                                  EdgeInsets.symmetric(
                                                      vertical: 12,
                                                      horizontal: 16),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20),
                                          child: Column(
                                            children: [
                                              SizedBox(
                                                height: 10,
                                              ),
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width:
                                                        MediaQuery.of(context)
                                                                .size
                                                                .width *
                                                            0.3,
                                                    child: Custombutton(
                                                      label: "Share link",
                                                      radius: 20,
                                                      onPressed: () async {
                                                        if (detailController
                                                            .text
                                                            .trim()
                                                            .isEmpty) {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                  "Text field is empty"),
                                                              backgroundColor:
                                                                  Colors.red,
                                                            ),
                                                          );
                                                          return;
                                                        }

                                                        if (detailController
                                                            .text
                                                            .trim()
                                                            .isEmpty) {
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                  "Replacement details are empty"),
                                                              backgroundColor:
                                                                  Colors.red,
                                                            ),
                                                          );
                                                          return;
                                                        }
                                                        _callShareLink(
                                                            whatsappswitchcontroller
                                                                .getSwitchValue(),
                                                            telegramswitchcontroller.getSwitchValue(),
                                                            detailController
                                                                .text
                                                                .toString(),
                                                            linkController.text
                                                                .toString(),context);
                                                      },
                                                    ),
                                                  ),
                                                  Row(
                                                    children: [
                                                      IconButton(
                                                        icon: Icon(
                                                            Icons.refresh,
                                                            size: 30),
                                                        tooltip: "Clear text",
                                                        onPressed: () {
                                                          detailController
                                                              .clear();
                                                          detailController
                                                              .clear();
                                                          linkController
                                                              .clear();
                                                          ScaffoldMessenger.of(
                                                                  context)
                                                              .showSnackBar(
                                                            SnackBar(
                                                              content: Text(
                                                                  "Text cleared"),
                                                              backgroundColor:
                                                                  Colors.green,
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      IconButton(
                                                        icon: Icon(Icons.copy,
                                                            size: 30),
                                                        tooltip:
                                                            "Copy to clipboard",
                                                        onPressed: () {
                                                          if (detailController
                                                              .text
                                                              .trim()
                                                              .isEmpty) {
                                                            ScaffoldMessenger
                                                                    .of(context)
                                                                .showSnackBar(
                                                              SnackBar(
                                                                content: Text(
                                                                    "Nothing to copy"),
                                                                backgroundColor:
                                                                    Colors.red,
                                                              ),
                                                            );
                                                          } else {
                                                            Clipboard.setData(
                                                                ClipboardData(
                                                                    text: detailController
                                                                        .text));
                                                            ScaffoldMessenger
                                                                    .of(context)
                                                                .showSnackBar(
                                                              SnackBar(
                                                                content: Text(
                                                                    "Copied to clipboard"),
                                                                backgroundColor:
                                                                    Colors
                                                                        .green,
                                                              ),
                                                            );
                                                          }
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        )
                                      ],
                                    )),
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    children: [
                                      Card(
                                        elevation: 1,
                                        color: Colors.green[50],
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12)),
                                        child: Obx(() => SwitchListTile(
                                          title: Text("Share on WhatsApp",
                                              style: TextStyle(fontWeight: FontWeight.w500,fontSize: 24)),
                                          value: whatsappswitchcontroller.isChecked.value,
                                          onChanged: (value) =>
                                              whatsappswitchcontroller.setButton(value),
                                          activeColor: Colors.green,
                                          secondary: IconIcons.whatsapp(height: 40,width: 40),
                                        )),
                                      ),
                                      SizedBox(height: 20),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        child: Card(
                                          color: Colors.blue[50],
                                          elevation: 1,
                                          shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12)),
                                          child: Obx(() => SwitchListTile(
                                            title: Text("Share on Telegram",
                                                style: TextStyle(fontWeight: FontWeight.w500,fontSize: 24)),
                                            value: telegramswitchcontroller.isChecked.value,
                                            onChanged: (value) =>
                                                telegramswitchcontroller.setButton(value),
                                            activeColor: Colors.blueAccent,

                                            secondary: IconIcons.telegram(height: 40,width: 40),
                                          )),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

  }

   void _callShareLink(bool isWhatsApp, bool isTelegram, String text, String link, BuildContext context) async {
     print("WhatsAPP: $isWhatsApp, Telegram: $isTelegram message: $text + $link");

     try {
       if (user == null) {
         throw Exception("User is not logged in");
       }
       if(shareLinkController.getShareLink()>=100){

         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text("No more links can be shared"),
             backgroundColor: Colors.red,
           ),);
         return;
       }

       String finalMessage="$text\n$link";
       print(finalMessage);


       bool res = await Dartservercotrollers().shareLink(user!.uid, finalMessage, isWhatsApp, isTelegram,false);
       print("res:$res");

       if(res) {
         shareLinkController.setShareLink(
             shareLinkController.getShareLink() + 1);
       }
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
           content: Text(res
               ? "Message sent successfully"
               : "Failed to send message"),
           backgroundColor: res ? Colors.green : Colors.red,
         ),
       );
     } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
           content: Text("Error: ${e.toString()}"),
           backgroundColor: Colors.red,
         ),
       );
     }
   }
}


