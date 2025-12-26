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

class Mobileembedcode extends StatefulWidget {
  Mobileembedcode({super.key});

  @override
  State<Mobileembedcode> createState() => _MobileembedcodeState();
}

class _MobileembedcodeState extends State<Mobileembedcode> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // 1. All state management and variables from the web version
  late final TextEditingController codeEmbedController;
  final embedCodeController = Get.put(Statscontroller(), tag: "embedCode");
  final User? user = FirebaseAuth.instance.currentUser;
  var isChecked = false.obs;
  TextEditingController manualCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 2. Initialize the controller and fetch data
    codeEmbedController = TextEditingController();
    getCount();
  }

  // 3. Copied data fetching logic from the web version
  void getCount() async {
    if (user == null) return;
    final res = await Dartservercotrollers().getCountsStats(user!.uid);
    if (mounted && res != null) {
      int count = 0;
      /*  for (var data in res) {
        if (data.containsKey("action") && data["action"] == "embedCode") {
          count = data["count"];
        }
      }*/
      count = res['embedCode'] ?? 0;
      print("count: $count");
      embedCodeController.count.value = count;
    }
  }

  void _embedCodeResponse(String link, String coupon) async {
    String? res =
        await Dartservercotrollers().getEmbededCode(user!.uid, link, coupon);
    if (res != null && res != "Note: No coupon found to modify") {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Code embedded successfully"),
        backgroundColor: Colors.green,
      ));
      codeEmbedController.text = res;
      isChecked.value = false;
      setState(() {
        embedCodeController
            .setEmbedCode(embedCodeController.getEmbedCode() + 1);
      });
      return;
    }
    if (res != null && res == "Note: No coupon found to modify") {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Failed to embedded"),
        backgroundColor: Colors.red,
      ));
      codeEmbedController.text = res;
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Failed to embedded"),
      backgroundColor: Colors.red,
    ));
  }

  @override
  void dispose() {
    codeEmbedController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(left: 12, right: 12, top: 8),
          // Adjusted margin for a cleaner look
          child: Column(
            children: [
              Mobileappbarwidget(),
              SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              SizedBox(
                  height: MediaQuery.of(context).size.height *
                      0.05), // Reduced top space a bit

              // 4. Hooked UI to the reactive controller
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      customContainer(
                        color: Color(0xFFB1EEBC),
                        text: "Total use counts", // Consistent naming
                        count: "${embedCodeController.count.value}",
                        imagePath: "assets/images/linkIcon.png",
                      ),
                      customContainer(
                        color: Color(0xFFEAA982),
                        text: "Remaining Count",
                        count: "${100 - embedCodeController.count.value}",
                        imagePath:
                            "assets/images/shortnerIcon.png", // Corrected icon
                      ),
                    ],
                  )),
              SizedBox(height: 24),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 8),
                    child: Text(
                      "Enter  Link", // More specific instruction
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Obx(() => Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            minLines: 3,
                            maxLines: 10,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            controller: codeEmbedController,
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: 12, horizontal: 16),
                            ),
                          ),
                          SizedBox(height: 10),
                          if (isChecked.value) ...[
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Enter code",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 5),
                                TextField(
                                  minLines: 3,
                                  maxLines: 10,
                                  keyboardType: TextInputType.multiline,
                                  textInputAction: TextInputAction.newline,
                                  controller: manualCodeController,
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 12, horizontal: 16),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          Row(
                            children: [
                              Checkbox(
                                value: isChecked.value,
                                onChanged: (value) {
                                  isChecked.value = !isChecked.value;
                                  print(isChecked.value);
                                },
                              ),
                              SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  "Check the box if you want to give code manually",
                                  style: TextStyle(fontSize: 16),
                                ),
                              )
                            ],
                          ),
                        ],
                      ))
                ],
              ),
              SizedBox(height: 24),

              // *** MODIFIED BUTTON LAYOUT STARTS HERE ***
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.refresh,
                          size: 30,
                        ),
                        tooltip: "Clear text",
                        onPressed: () => codeEmbedController.clear(),
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.copy,
                          size: 30,
                        ),
                        tooltip: "Copy to clipboard",
                        onPressed: () {
                          if (codeEmbedController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Nothing to copy"),
                                backgroundColor: Colors.red));
                          } else {
                            Clipboard.setData(
                                ClipboardData(text: codeEmbedController.text));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Copied to clipboard"),
                                backgroundColor: Colors.green));
                          }
                        },
                      ),
                    ],
                  ),
                  Custombutton(
                    label: "Embed Code",
                    radius: 20,
                    onPressed: () async {
                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("You are not logged in.")));
                        return;
                      }
                      if (codeEmbedController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("Text field is empty"),
                            backgroundColor: Colors.red));
                        return;
                      }
                      if (embedCodeController.count.value >= 100) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("You have reached the limit."),
                            backgroundColor: Colors.red));
                        return;
                      }

                      // API Call would go here. For now, we simulate success.
                      // String? result = await Dartservercotrollers().embedVideoCode(user!.uid, codeEmbedController.text);

                      _embedCodeResponse(
                          codeEmbedController.text, manualCodeController.text);
                    },
                  ),

                  SizedBox(width: 16),
                  // Space between main button and the column of icons

                  // Column of icons on the Right
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
