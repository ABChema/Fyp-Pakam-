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

// 1. Converted to a StatefulWidget
class MobileShortner extends StatefulWidget {
  MobileShortner({super.key});

  @override
  State<MobileShortner> createState() => _MobileShortnerState();
}

class _MobileShortnerState extends State<MobileShortner> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // 2. All state management and variables from the web version
  late final TextEditingController textBriefer;
  final User? user = FirebaseAuth.instance.currentUser;
  final countsController = Get.put(Statscontroller(),
      tag: "textBriefer"); // Changed tag to match web

  // 3. Implemented initState to initialize controller and fetch data
  @override
  void initState() {
    super.initState();
    textBriefer = TextEditingController();
    getCount();
  }

  // 4. Data fetching logic from the web version
  void getCount() async {
    if (user == null) return;
    final res = await Dartservercotrollers().getCountsStats(user!.uid);
    if (mounted && res != null) {
      int count = 0;
     /* for (var data in res) {
        if (data.containsKey("action") && data["action"] == "textBriefer") {
          count = data["count"];
        }
      }*/
      count=res['textBriefer']??0;
      countsController.count.value = count;
    }
  }

  @override
  void dispose() {
    textBriefer.dispose();
    super.dispose();
  }

  // 5. API call handler from the web version
  void handleShortenRequest(User user, TextEditingController controller) async {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(child: CircularProgressIndicator()));

    String? res =
        await Dartservercotrollers().textBriefer(user.uid, controller.text);

    Navigator.pop(context); // Close loading dialog

    if (mounted) {
      if (res != null && res.isNotEmpty) {
        setState(() {
          textBriefer.text = res;
        });
        countsController.setTextBriefer(countsController.count.value + 1);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Text shortened successfully!"),
            backgroundColor: Colors.green));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Failed to shorten text. Please try again."),
            backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          // Adjusted margin
          child: Column(
            children: [
              Mobileappbarwidget(),
              SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              SizedBox(
                  height: MediaQuery.of(context).size.height *
                      0.05), // Adjusted space

              // 6. Hooked UI to reactive controller
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      customContainer(
                        color: Color(0xFFB1EEBC),
                        text: "Total use counts",
                        count: "${countsController.count.value}",
                        imagePath: "assets/images/shortnerIcon.png",
                      ),
                      customContainer(
                        color: Color(0xFFEAA982),
                        text: "Remaining Count",
                        count: "${100 - countsController.count.value}",
                        imagePath: "assets/images/shortnerIcon.png",
                      ),
                    ],
                  )),
              SizedBox(height: 16),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 8),
                    child: Text(
                      "Enter Detail  Note: Detail should be more than 20 words",
                      // Clearer label
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  TextField(
                    minLines: 7,
                    maxLines: 10,
                    keyboardType: TextInputType.multiline,
                    controller: textBriefer,
                    decoration: InputDecoration(
                      // hintText: "Must be more than 20 words...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),

              // 7. Preserved button layout and integrated full logic
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(Icons.refresh, size: 30),
                        tooltip: "Clear text",
                        onPressed: () => textBriefer.clear(),
                      ),
                      IconButton(
                        icon: Icon(Icons.copy, size: 30),
                        tooltip: "Copy to clipboard",
                        onPressed: () {
                          if (textBriefer.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Nothing to copy"),
                                backgroundColor: Colors.red));
                          } else {
                            Clipboard.setData(
                                ClipboardData(text: textBriefer.text));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Copied to clipboard"),
                                backgroundColor: Colors.green));
                          }
                        },
                      ),
                    ],
                  ),
                  Custombutton(
                    label: "Short",
                    radius: 20,
                    onPressed: () {
                      if (user == null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("You are not logged in."),
                            backgroundColor: Colors.red));
                        return;
                      }

                      String inputText = textBriefer.text.trim();

                      if (inputText.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("Text field cannot be empty"),
                            backgroundColor: Colors.red));
                      } else if (inputText.split(RegExp(r'\s+')).length < 20) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("Please enter more than 20 words"),
                            backgroundColor: Colors.red));
                      } else if (countsController.count.value >= 100) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("You have reached the limit"),
                            backgroundColor: Colors.red));
                      } else {
                        handleShortenRequest(user!, textBriefer);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
