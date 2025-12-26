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

// 1. Converted to StatefulWidget
class Mobiletextreplace extends StatefulWidget {
  Mobiletextreplace({super.key});

  @override
  State<Mobiletextreplace> createState() => _MobiletextreplaceState();
}

class _MobiletextreplaceState extends State<Mobiletextreplace> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // 2. Copied all state management and variables from WebTextReplacer
  final textReplacerConroller = Get.put(Statscontroller(), tag: "textReplacer");
  final User? user = FirebaseAuth.instance.currentUser;

  // Controllers for our text fields
  final detailController = TextEditingController();
  final txtController = TextEditingController();

  // Data structures to hold the replacement logic
  Map<String, String> replacementsMap = {}; // Holds all replacement entries
  Map<String, dynamic> data = {}; // Holds the final data structure

  // 3. Added initState and data fetching logic
  @override
  void initState() {
    super.initState();
    getCount();
  }

  void getCount() async {
    if (user == null) return;
    final res = await Dartservercotrollers().getCountsStats(user!.uid);
    if (mounted && res != null) {
      int count = 0;
     /* for (var data in res) {
        if (data.containsKey("action") && data["action"] == "textReplacer") {
          count = data["count"];
        }
      }*/
      count=res['textReplacer']??0;
      textReplacerConroller.count.value = count;
    }
  }

  // 4. Copied the entire `showReplaceDialog` function
  void showReplaceDialog({
    required BuildContext context,
    required TextEditingController sourceController,
    required TextEditingController targetController,
  }) {
    if (sourceController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Please enter text first before adding replacements"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final replaceFromController = TextEditingController();
    final replaceToController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        String errorMessage = '';
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9, // Responsive width for mobile
                padding: EdgeInsets.all(20),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Replace Text", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      SizedBox(height: 20),
                      TextField(controller: replaceFromController, decoration: InputDecoration(border: OutlineInputBorder(), hintText: "Replace From")),
                      SizedBox(height: 10),
                      TextField(controller: replaceToController, decoration: InputDecoration(border: OutlineInputBorder(), hintText: "Replace To")),
                      SizedBox(height: 10),
                      if (errorMessage.isNotEmpty)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(5), border: Border.all(color: Colors.red.withOpacity(0.3))),
                          child: Text(errorMessage, style: TextStyle(color: Colors.red, fontSize: 12)),
                        ),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
                          SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              String from = replaceFromController.text.trim();
                              String to = replaceToController.text.trim();
                              setStateDialog(() => errorMessage = '');
                              if (from.isEmpty || to.isEmpty) {
                                setStateDialog(() => errorMessage = "Please fill both 'Replace From' and 'Replace To' fields");
                                return;
                              }
                              final pattern = RegExp(r'\b' + RegExp.escape(from) + r'\b');
                              if (!pattern.hasMatch(sourceController.text)) {
                                setStateDialog(() => errorMessage = "The exact word '$from' was not found in the main text.");
                                return;
                              }
                              setState(() {
                                replacementsMap[from] = to;
                                data = {"text": sourceController.text, "replacements": replacementsMap};
                                targetController.text = replacementsMap.entries.map((entry) => '"${entry.key}": "${entry.value}"').join(',\n');
                              });
                              Navigator.pop(context);
                            },
                            child: Text("Confirm"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            children: [
              Mobileappbarwidget(),
              SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),

              // 5. Hooked up state management to the UI
              Obx(() => Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  customContainer(
                    color: Color(0xFFB1EEBC),
                    text: "Total use counts",
                    count: "${textReplacerConroller.count.value}",
                    imagePath: "assets/images/linkIcon.png", // Changed icon to match web
                  ),
                  customContainer(
                    color: Color(0xFFEAA982),
                    text: "Remaining Count",
                    count: "${100 - textReplacerConroller.count.value}",
                    imagePath: "assets/images/shortnerIcon.png", // Changed icon to match web
                  ),
                ],
              )),
              SizedBox(height: 24),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Main text input
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8),
                    child: Text("Enter Text", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  TextField(
                    minLines: 4,
                    maxLines: 10,
                    controller: detailController,
                    onChanged: (value) {
                      if (replacementsMap.isNotEmpty) {
                        List<String> keysToRemove = replacementsMap.keys.where((key) => !value.contains(key)).toList();
                        setState(() {
                          for (String key in keysToRemove) {
                            replacementsMap.remove(key);
                          }
                          txtController.text = replacementsMap.entries.map((entry) => '"${entry.key}": "${entry.value}"').join(',\n');
                          data = {"text": value, "replacements": replacementsMap};
                        });
                      }
                    },
                    decoration: InputDecoration(hintText: "Enter your text here...", border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  ),
                  SizedBox(height: 16),

                  // Replacement details input
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8),
                    child: Text("Replacement Details", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  TextField(
                    minLines: 3,
                    maxLines: 5,
                    readOnly: true,
                    controller: txtController,
                    decoration: InputDecoration(
                      hintText: "Replacement rules appear here...",
                      suffixIcon: IconButton(
                        icon: Icon(Icons.add),
                        tooltip: "Add replacements",
                        onPressed: () => showReplaceDialog(context: context, sourceController: detailController, targetController: txtController),
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),

              // 6. Hooked up all the button functionalities
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: Icon(Icons.refresh, size: 30),
                          tooltip: "Clear all",
                          onPressed: () {
                            setState(() {
                              detailController.clear();
                              txtController.clear();
                              replacementsMap.clear();
                              data.clear();
                            });
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("All fields cleared"), backgroundColor: Colors.green));
                          },
                        ),
                        SizedBox(width: 8),
                        IconButton(
                          icon: Icon(Icons.copy, size: 30),
                          tooltip: "Copy to clipboard",
                          onPressed: () {
                            if (detailController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Nothing to copy"), backgroundColor: Colors.red));
                            } else {
                              Clipboard.setData(ClipboardData(text: detailController.text));
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Copied to clipboard"), backgroundColor: Colors.green));
                            }
                          },
                        ),
                      ],
                    ),
                    Custombutton(
                      label: "Replace",
                      radius: 20,
                      onPressed: () async {
                        if (detailController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Text field is empty"), backgroundColor: Colors.red));
                          return;
                        }
                        if (replacementsMap.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Please add at least one replacement"), backgroundColor: Colors.red));
                          return;
                        }
                        if (textReplacerConroller.count.value >= 100) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("You have reached the limit"), backgroundColor: Colors.red));
                          return;
                        }
                        data = {"text": detailController.text, "replacements": replacementsMap};
                        String? result = await Dartservercotrollers().textreplacer(user!.uid, data);
                        if (mounted && result != null && result.isNotEmpty && !result.toLowerCase().contains("error")) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Text replacement successful!"), backgroundColor: Colors.green));
                          setState(() {
                            detailController.text = result;
                            txtController.clear();
                            replacementsMap.clear();
                            data.clear();
                          });
                          textReplacerConroller.setTextReplacer(textReplacerConroller.count.value + 1);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Text replacement failed."), backgroundColor: Colors.red));
                        }
                      },
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}