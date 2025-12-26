import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../Controller/StatsController.dart';
import '../../Controller/SwitchController.dart';
import '../../Services/DartService/dartServerCotrollers.dart';
import '../../components/CustomButton.dart';
import '../../components/DekstopSidebar.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/customContainer.dart';

class Desktoptextreplacer extends StatefulWidget {
  const Desktoptextreplacer({super.key});

  @override
  State<Desktoptextreplacer> createState() => _DesktoptextreplacerState();
}

class _DesktoptextreplacerState extends State<Desktoptextreplacer> {
  final textReplacerConroller=Get.put(Statscontroller(),tag: "textReplacer");
  User?user=FirebaseAuth.instance.currentUser;
  @override
  void initState() {
    super.initState();
    getCount();
  }
  void getCount()async{
    final res=await Dartservercotrollers().getCountsStats(user!.uid,);
    if(res!=null){
      int count=0;
     /* for(var data in res){
        if(data.containsKey("action")&&data["action"]=="textReplacer"){
          count=data["count"];
        }
      }*/
      count=res['textReplacer']??0;
      print("count print$count");
      textReplacerConroller.count.value=count;
      setState(() {

      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final SwitchController controller = Get.put(SwitchController(),tag: "textReplacer");
    final txtController = TextEditingController();
    final detailController = TextEditingController();
    User? user=FirebaseAuth.instance.currentUser;
    Map<String, String> replacementsMap = {}; // Holds all replacement entries
    Map<String, dynamic> data = {}; // Holds the final data structure

    void showReplaceDialog({
      required BuildContext context,
      required TextEditingController sourceController,
      required TextEditingController targetController,
    }) {
      // First check if the main text field is empty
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
            builder: (context, setState) {
              return Dialog(
                child: Container(
                  width: 400, // Fixed width - adjust as needed
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        "Replace Text",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 20),

                      // Content
                      TextField(

                        controller: replaceFromController,
                        decoration: InputDecoration(

                          border: OutlineInputBorder(),
                          hintText: "Replace From",
                        ),
                      ),
                      SizedBox(height: 10),
                      TextField(
                        controller: replaceToController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(),
                          hintText: "Replace To",
                        ),
                      ),

                      // Show error message within dialog with fixed height container
                      SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        height: errorMessage.isNotEmpty ? null : 0, // Dynamic height based on error
                        child: errorMessage.isNotEmpty
                            ? Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(color: Colors.red.withOpacity(0.3)),
                          ),
                          child: Text(
                            errorMessage,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        )
                            : SizedBox.shrink(),
                      ),

                      SizedBox(height: 20),

                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text("Cancel"),
                          ),
                          SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              String from = replaceFromController.text.trim();
                              String to = replaceToController.text.trim();

                              // Reset error message
                              setState(() {
                                errorMessage = '';
                              });

                              // Validation: Check if both fields are filled
                              if (from.isEmpty || to.isEmpty) {
                                setState(() {
                                  errorMessage = "Please enter both 'Replace From' and 'Replace To' fields";
                                });
                                return;
                              }

                              // Validation: Check if the "Replace From" text exists as a whole word in the main text
                              // Use a regular expression to match whole words.
                              // \b matches word boundaries.
                              // RegExp.escape is used to ensure that special characters in 'from' are treated literally.
                              final pattern = RegExp(r'\b' + RegExp.escape(from) + r'\b');
                              if (!pattern.hasMatch(sourceController.text)) {
                                String modifiedErrorMessage = "The exact word '$from' is not found in the main text field. Please ensure it's a whole word and not part of another word or a single alphabet if it's part of a word.";
                                if (from.toLowerCase() == 'a') {
                                  modifiedErrorMessage = "The exact word '$from' is not found in the main text field. Please ensure it's a whole word. For 'a', it must be a standalone 'a', not part of another word (e.g., 'apple').";
                                }
                                setState(() {
                                  errorMessage = modifiedErrorMessage;
                                });
                                return;
                              }

                              // If validation passes, proceed with the replacement
                              // Update the map
                              replacementsMap[from] = to;

                              // Update the final data map
                              data = {
                                "text": sourceController.text,
                                "replacements": replacementsMap,
                              };

                              // Show updated replacements in readonly field
                              targetController.text = replacementsMap.entries
                                  .map((entry) => '"${entry.key}": "${entry.value}"')
                                  .join(',\n');

                              // Show success message on main screen after dialog closes
                              Navigator.pop(context);

                              print(data); // Optional: Debug print
                            },
                            child: Text("Confirm"),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      );
    }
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
                      height: MediaQuery.of(context).size.height*0.85,
                      padding: EdgeInsets.only(left: 5,right: 5, top: 10, ),
                      margin: EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          borderRadius:BorderRadius.circular(10) ,
                          border: Border.all(
                              width: 1
                          )
                      ),
                      child: SingleChildScrollView(
                        child:   Desktopsidebar(),

                      ),
                    ),
                  ),
                  SizedBox(width: 20), // Space between Sidebar and Content

                  // Right Content wrapped in SingleChildScrollView for vertical scrolling
                  Expanded(
                    flex: 8,
                    child: Container(
                      height: MediaQuery.of(context).size.height*0.85,
                      margin: EdgeInsets.only(bottom: 5),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          borderRadius:BorderRadius.circular(10) ,
                          border: Border.all(
                              width: 1
                          )
                      ),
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
                                      mainAxisAlignment: MainAxisAlignment.start,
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
                                                  count: "${textReplacerConroller.count.value}",
                                                  imagePath:
                                                  "assets/images/linkIcon.png",
                                                  isDesktop: true,
                                                  height: MediaQuery.of(context).size.height*0.25,
                                                  width: MediaQuery.of(context).size.width*0.15,
                                                ),
                                                customContainer(
                                                  color: Color(0xFFEAA982),
                                                  text: "Remaining Count",
                                                  count: "${100-textReplacerConroller.count.value}",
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
                                          "Enter Text",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        SizedBox(
                                          width:
                                          MediaQuery.of(context).size.width *
                                              0.4,
                                          child: TextField(
                                            minLines: 2,
                                            maxLines: 10,
                                            keyboardType: TextInputType.multiline,
                                            textInputAction:
                                            TextInputAction.newline,
                                            controller: detailController,
                                            onChanged: (value) {
                                              // Clear replacements when main text changes
                                              if (replacementsMap.isNotEmpty) {
                                                // Check if any of the replacement keys still exist in the text
                                                List<String> keysToRemove = [];
                                                for (String key in replacementsMap.keys) {
                                                  if (!value.contains(key)) {
                                                    keysToRemove.add(key);
                                                  }
                                                }

                                                // Remove invalid keys
                                                for (String key in keysToRemove) {
                                                  replacementsMap.remove(key);
                                                }

                                                // Update the display
                                                txtController.text = replacementsMap.entries
                                                    .map((entry) => '"${entry.key}": "${entry.value}"')
                                                    .join(',\n');

                                                // Update data
                                                data = {
                                                  "text": value,
                                                  "replacements": replacementsMap,
                                                };
                                              }
                                            },
                                            decoration: InputDecoration(
                                              hintText: "Enter your text here...",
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
                                          "Replacement details  Note: Only words could be replaced not alphabets.",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        SizedBox(
                                          width:
                                          MediaQuery.of(context).size.width *
                                              0.4,
                                          child: TextField(
                                            minLines: 2,
                                            maxLines: 10,
                                            readOnly: true,
                                            keyboardType: TextInputType.multiline,
                                            textInputAction:
                                            TextInputAction.newline,
                                            controller: txtController,
                                            decoration: InputDecoration(
                                              hintText: "Replacement ...",
                                              suffixIcon: IconButton(
                                                onPressed: () {
                                                  showReplaceDialog(
                                                    context: context,
                                                    sourceController: detailController,
                                                    targetController: txtController,
                                                  );
                                                },
                                                icon: Icon(Icons.add),
                                                tooltip: "Add replacements",
                                              ),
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
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                        0.3,
                                                    child:
                                                    Custombutton(
                                                      label: "Replace",
                                                      radius: 20,
                                                      onPressed: () async {
                                                        if (detailController.text.trim().isEmpty) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("Text field is empty"),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                          return;
                                                        }

                                                        if (replacementsMap.isEmpty) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("Please add at least one replacement"),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                          return;
                                                        }
                                                        if(textReplacerConroller.count.value>=100) {

                                                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("You have reached the limit"),backgroundColor: Colors.red,));
                                                          return;

                                                        }

                                                        // Update data before sending
                                                        data = {
                                                          "text": detailController.text,
                                                          "replacements": replacementsMap,
                                                        };

                                                        String? result = await Dartservercotrollers().textreplacer(user!.uid, data);

                                                        if (result != null && result.isNotEmpty && !result.toLowerCase().contains("error")) {
                                                          print(result);
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("Text replacement successful!"),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                          // Clear both fields
                                                          //detailController.clear();
                                                          detailController.text=result;
                                                          txtController.clear();
                                                          replacementsMap.clear(); // optional: reset replacements
                                                          data.clear();
                                                          textReplacerConroller.setTextReplacer(textReplacerConroller.count.value+1);
                                                        } else {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("Text replacement failed."),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                          print("Error: $result");
                                                        }
                                                      },
                                                    ),
                                                  ),

                                                  Row(
                                                    children: [
                                                      IconButton(
                                                        icon: Icon(Icons.refresh, size: 30),
                                                        tooltip: "Clear all",
                                                        onPressed: () {
                                                          detailController.clear();
                                                          txtController.clear();
                                                          replacementsMap.clear();
                                                          data.clear();
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text("All fields cleared"),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                      IconButton(
                                                        icon: Icon(Icons.copy, size: 30),
                                                        tooltip: "Copy to clipboard",
                                                        onPressed: () {
                                                          if (detailController.text.trim().isEmpty) {
                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              SnackBar(
                                                                content: Text("Nothing to copy"),
                                                                backgroundColor: Colors.red,
                                                              ),
                                                            );
                                                          } else {
                                                            Clipboard.setData(ClipboardData(text: detailController.text));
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