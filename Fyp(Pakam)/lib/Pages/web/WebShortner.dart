import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyppakam/Controller/StatsController.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/WebSideBar.dart';
import 'package:get/get.dart';

import '../../Controller/SwitchController.dart';
import '../../components/CustomButton.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/customContainer.dart';
class Webshortner extends StatefulWidget {
   Webshortner({super.key});

  @override
  State<Webshortner> createState() => _WebshortnerState();
}

class _WebshortnerState extends State<Webshortner> {
   User?user=FirebaseAuth.instance.currentUser;
   final countsController=Get.put(Statscontroller(),tag: "linkBriefer");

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
/*       for(var data in res){

         if(data.containsKey("action")&&data["action"]=="textBriefer"){
           count=data["count"];
           print(data['count']);
         }
       }*/
       count=res['textBriefer']??0;
       print("count print$count");
       countsController.count.value=count;
       setState(() {

       });

     }
   }




  @override
  Widget build(BuildContext context) {
    final textBriefer = TextEditingController();
    void handleShortenRequest(User user, TextEditingController controller) async {
      String? res = await Dartservercotrollers().textBriefer(user.uid, controller.text);

      if (res != null && res.isNotEmpty) {
        textBriefer.text=res;
        countsController.setTextBriefer(countsController.count.value+1);
      } else {
        Get.snackbar("Error", "No response or empty result");
      }
    }
    User? user =FirebaseAuth.instance.currentUser;
    final SwitchController controller =
    Get.put(SwitchController(), tag: "shortner");

    return Scaffold(
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        // Adding margin for the main body
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AppBar
            DesktopandWebappbarwidget(),
            SizedBox(height: 20), // Space between AppBar and main content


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
                                          return
                                            Row(
                                              spacing: 10,
                                              children: [
                                                customContainer(
                                                  color: Color(0xFFB1EEBC),
                                                  text: "Total use counts",
                                                  count: "${countsController.count.value}",
                                                  imagePath:
                                                  "assets/images/linkIcon.png",
                                                  isDesktop: true,
                                                  height: MediaQuery.of(context).size.height*0.25,
                                                  width: MediaQuery.of(context).size.width*0.15,
                                                ),
                                                customContainer(
                                                  color: Color(0xFFEAA982),
                                                  text: "Remaining Count",
                                                  count: "${100-countsController.count.value}",
                                                  imagePath:
                                                  "assets/images/shortnerIcon.png",
                                                  height: MediaQuery.of(context).size.height*0.25,
                                                  width: MediaQuery.of(context).size.width*0.15,
                                                  isDesktop: true,
                                                ),
                                              ],
                                            );

                                        },),
                                        SizedBox(
                                          height: 20,
                                        ),
                                        Text(
                                          "Enter Details    Note: Details should contain more than 20 words",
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
                                            minLines: 7,
                                            maxLines: 10,
                                            keyboardType:
                                            TextInputType.multiline,
                                            textInputAction:
                                            TextInputAction.newline,
                                            controller: textBriefer,
                                            decoration: InputDecoration(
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
                                               // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                      width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                          0.3,
                                                      child:
                                                      Custombutton(
                                                        label: "Short",
                                                        radius: 20,
                                                        onPressed: () {
                                                          String inputText = textBriefer.text.trim();

                                                          if (inputText.isEmpty) {
                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                content: Text("Text field cannot be empty"),
                                                                backgroundColor: Colors.red,
                                                              ),
                                                            );
                                                          } else if (inputText.split(RegExp(r'\s+')).length < 20) {
                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                content: Text("Please enter more than 20 words"),
                                                                backgroundColor: Colors.red,
                                                              ),
                                                            );
                                                          }
                                                          else if(countsController.count.value>=100){
                                                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("You have reached the limit"),backgroundColor: Colors.red,));

                                                          }
                                                          else {

                                                            handleShortenRequest(user!, textBriefer);
                                                          }
                                                        },
                                                      ),

                                                  ),
                                                  Row(
                                                    children: [
                                                      IconButton(
                                                        icon: Icon(Icons.refresh, size: 30),
                                                        tooltip: "Clear text",
                                                        onPressed: () {
                                                          textBriefer.clear();
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("Text cleared"),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      IconButton(
                                                        icon: Icon(Icons.copy, size: 30),
                                                        tooltip: "Copy to clipboard",
                                                        onPressed: () {
                                                          if (textBriefer.text.trim().isEmpty) {
                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                content: Text("Nothing to copy"),
                                                                backgroundColor: Colors.red,
                                                              ),
                                                            );
                                                          } else {
                                                            Clipboard.setData(ClipboardData(text: textBriefer.text));
                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                content: Text("Copied to clipboard"),
                                                                backgroundColor: Colors.green,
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
}
