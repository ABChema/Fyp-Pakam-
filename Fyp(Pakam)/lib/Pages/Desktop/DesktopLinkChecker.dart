import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../Controller/StatsController.dart';
import '../../Services/DartService/dartServerCotrollers.dart';
import '../../components/CustomButton.dart';
import '../../components/DekstopSidebar.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/customContainer.dart';

class Desktoplinkchecker extends StatefulWidget {
  const Desktoplinkchecker({super.key});

  @override
  State<Desktoplinkchecker> createState() => _DesktoplinkcheckerState();
}

class _DesktoplinkcheckerState extends State<Desktoplinkchecker> {
  final linkCheckerController = Get.put(Statscontroller(), tag: "linkChecker");

  @override
  void initState() {
    super.initState();
    getCount();
  }

  void getCount() async {
    final res = await Dartservercotrollers().getCountsStats(
      FirebaseAuth.instance.currentUser!.uid,
    );
    if (res != null) {
      int count = 0;
      /*  for(var data in res){
        if(data.containsKey("action")&&data["action"]=="linkChecker"){
          count=data["count"];
        }
      }*/
      count = res['linkChecker'] ?? 0;
      print("count print$count");
      linkCheckerController.count.value = count;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final linkController = TextEditingController();
    return Scaffold(
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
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
                        child: Desktopsidebar(),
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
                                          return Row(
                                            spacing: 10,
                                            children: [
                                              customContainer(
                                                color: Color(0xFFB1EEBC),
                                                text: "Total use counts",
                                                count: linkCheckerController
                                                    .getLinkChecker()
                                                    .toString(),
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
                                                count:
                                                    "${100 - linkCheckerController.getLinkChecker()}",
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
                                        }),
                                        SizedBox(
                                          height: 20,
                                        ),
                                        Text(
                                          "Enter Link",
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
                                            controller: linkController,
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

                                        // Result message display
/*
                                        if (resultMessage!=null)
                                          Container(
                                            width: MediaQuery.of(context).size.width*0.4,
                                            padding: EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100],
                                              borderRadius: BorderRadius.circular(8),
                                              border: Border.all(color: Colors.grey[300]!),
                                            ),
                                            child: Text(
                                              resultMessage,
                                              style: TextStyle(fontSize: 14),
                                            ),
                                          ),
*/

                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 20),
                                          child: Column(
                                            children: [
                                              SizedBox(
                                                height: 10,
                                              ),
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 20),
                                                child: Column(
                                                  children: [
                                                    SizedBox(
                                                      height: 10,
                                                    ),
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        SizedBox(
                                                          width: MediaQuery.of(
                                                                      context)
                                                                  .size
                                                                  .width *
                                                              0.3,
                                                          child: Custombutton(
                                                            label: "Check Link",
                                                            radius: 20,
                                                            onPressed:
                                                                () async {
                                                              if (linkController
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
                                                                        Colors
                                                                            .red,
                                                                  ),
                                                                );
                                                                return;
                                                              }
                                                              if (linkCheckerController
                                                                      .getLinkChecker() >=
                                                                  100) {
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                    content: Text(
                                                                        "No more links can be checked"),
                                                                    backgroundColor:
                                                                        Colors
                                                                            .red,
                                                                  ),
                                                                );
                                                                return;
                                                              }

                                                              bool? res = await Dartservercotrollers()
                                                                  .getlinkChecker(
                                                                      FirebaseAuth
                                                                          .instance
                                                                          .currentUser!
                                                                          .uid,
                                                                      linkController
                                                                          .text,
                                                                      context);
                                                              if (res == true) {
                                                                linkController
                                                                        .text =
                                                                    "Link has already been shared";
                                                                linkCheckerController
                                                                    .setLinkChecker(
                                                                        linkCheckerController.getLinkChecker() +
                                                                            1);
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                    content: Text(
                                                                        "Link checked"),
                                                                    backgroundColor:
                                                                        Colors
                                                                            .green,
                                                                  ),
                                                                );
                                                              } else if (res ==
                                                                  false) {
                                                                linkController
                                                                        .text =
                                                                    "Link is not shared";
                                                                linkCheckerController
                                                                    .setLinkChecker(
                                                                        linkCheckerController.getLinkChecker() +
                                                                            1);
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                    content: Text(
                                                                        "Link checked"),
                                                                    backgroundColor:
                                                                        Colors
                                                                            .green,
                                                                  ),
                                                                );
                                                              }
                                                            },
                                                          ),
                                                        ),
                                                        Row(
                                                          children: [
                                                            IconButton(
                                                              icon: Icon(
                                                                  Icons.refresh,
                                                                  size: 30),
                                                              tooltip:
                                                                  "Clear text",
                                                              onPressed: () {
                                                                linkController
                                                                    .clear();
                                                                ScaffoldMessenger.of(
                                                                        context)
                                                                    .showSnackBar(
                                                                  SnackBar(
                                                                    content: Text(
                                                                        "Text cleared"),
                                                                    backgroundColor:
                                                                        Colors
                                                                            .green,
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                            IconButton(
                                                              icon: Icon(
                                                                  Icons.copy,
                                                                  size: 30),
                                                              tooltip:
                                                                  "Copy to clipboard",
                                                              onPressed: () {
                                                                if (linkController
                                                                    .text
                                                                    .trim()
                                                                    .isEmpty) {
                                                                  ScaffoldMessenger.of(
                                                                          context)
                                                                      .showSnackBar(
                                                                    SnackBar(
                                                                      content: Text(
                                                                          "Nothing to copy"),
                                                                      backgroundColor:
                                                                          Colors
                                                                              .red,
                                                                    ),
                                                                  );
                                                                } else {
                                                                  Clipboard.setData(
                                                                      ClipboardData(
                                                                          text:
                                                                              linkController.text));
                                                                  ScaffoldMessenger.of(
                                                                          context)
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
