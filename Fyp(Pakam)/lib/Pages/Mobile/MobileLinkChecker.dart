import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../Controller/StatsController.dart';
import '../../Services/DartService/dartServerCotrollers.dart';
import '../../components/CustomButton.dart';
import '../../components/CustomDrawerMobile.dart';
import '../../components/customContainer.dart';
import '../../components/mobileAppBarWidget.dart';
import '../../components/mobileAppbarIntroWidget.dart';

class Mobilelinkchecker extends StatefulWidget {
  Mobilelinkchecker({super.key});

  @override
  State<Mobilelinkchecker> createState() => _MobilelinkcheckerState();
}

class _MobilelinkcheckerState extends State<Mobilelinkchecker> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late TextEditingController linkController;

  final linkCheckerController = Get.put(Statscontroller(), tag: "linkChecker");
  final User? user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    linkController = TextEditingController();
    getCount();
  }

  void getCount() async {
    if (user == null) return;
    final res = await Dartservercotrollers().getCountsStats(user!.uid);
    if (mounted && res != null) {
      int count = 0;
     /* for (var data in res) {
        if (data.containsKey("action") && data["action"] == "linkChecker") {
          count = data["count"];
        }
      }*/
      count=res['linkChecker']??0;
      print("count: $count");
      linkCheckerController.count.value = count;
    }
  }

  @override
  void dispose() {
    linkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(left: 8, right: 8),
          child: Column(
            children: [
              Mobileappbarwidget(),
              SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),

              Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  customContainer(
                    color: Color(0xFFB1EEBC),
                    text: "Total use counts",
                    count: "${linkCheckerController.count.value}",
                    imagePath: "assets/images/linkIcon.png",
                  ),
                  customContainer(
                    color: Color(0xFFEAA982),
                    text: "Remaining Count",
                    count: "${100 - linkCheckerController.count.value}",
                    imagePath: "assets/images/shortnerIcon.png",
                  ),
                ],
              )),
              SizedBox(height: 16),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0,horizontal: 8),
                    child: Text(
                      "Enter Link",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  TextField(
                    minLines: 7,
                    maxLines: 10,
                    keyboardType: TextInputType.url,
                    controller: linkController,
                    decoration: InputDecoration(
                      //hintText: "",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                  SizedBox(height: 16),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(Icons.refresh, size: 30),
                        tooltip: "Clear text",
                        onPressed: () {
                          linkController.clear();
                        },
                      ),
                      SizedBox(width: 8), // Space between icons
                      IconButton(
                        icon: Icon(Icons.copy, size: 30),
                        tooltip: "Copy to clipboard",
                        onPressed: () {
                          if (linkController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Nothing to copy"), backgroundColor: Colors.red));
                          } else {
                            Clipboard.setData(ClipboardData(text: linkController.text));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Copied to clipboard"), backgroundColor: Colors.green));
                          }
                        },
                      ),
                    ],
                  ),

                  SizedBox(height: 10), // Space between icon row and the main button

                  // Main action button
                  Custombutton(
                    label: "Check Link",
                    radius: 20,
                    onPressed: () async {
                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("You are not logged in.")));
                        return;
                      }
                      if (linkController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Text field is empty"), backgroundColor: Colors.red));
                        return;
                      }
                      if (linkCheckerController.count.value >= 100) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("You have reached the limit for checking links."), backgroundColor: Colors.red));
                        return;
                      }

                      showDialog(context: context, barrierDismissible: false, builder: (context) => Center(child: CircularProgressIndicator()));

                      bool? res = await Dartservercotrollers().getlinkChecker(user!.uid, linkController.text, context);

                      Navigator.pop(context);

                      if (res == true) {
                        linkController.text = "Result: This link has already been shared.";
                        linkCheckerController.setLinkChecker(linkCheckerController.count.value + 1);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Link checked successfully!"), backgroundColor: Colors.green));
                      } else if (res == false) {
                        linkController.text = "Result: This link has not been shared.";
                        linkCheckerController.setLinkChecker(linkCheckerController.count.value + 1);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Link checked successfully!"), backgroundColor: Colors.green));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to check link. Please try again."), backgroundColor: Colors.red));
                      }
                    },
                  ),
                ],
              ),
              // *** MODIFIED BUTTON LAYOUT ENDS HERE ***
            ],
          ),
        ),
      ),
    );
  }
}