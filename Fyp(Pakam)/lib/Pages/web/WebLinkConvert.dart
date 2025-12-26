import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/WebSideBar.dart';
import 'package:get/get.dart';
import 'package:icon_icons/icon_icons.dart';
import '../../Controller/StatsController.dart';
import '../../Controller/SwitchController.dart';
import '../../components/CustomButton.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/customContainer.dart';

class Weblinkconvert extends StatefulWidget {
  const Weblinkconvert({super.key});

  @override
  State<Weblinkconvert> createState() => _WeblinkconvertState();
}

class _WeblinkconvertState extends State<Weblinkconvert> {
  final linkConverterController =
      Get.put(Statscontroller(), tag: "linkConverter");
  final SwitchController whatsappswitchcontroller =
      Get.put(SwitchController(), tag: "whatsapp_switch");

  final SwitchController telegramswitchcontroller =
      Get.put(SwitchController(), tag: "telegram_switch");
  final linkController = TextEditingController();
  final bitlyTokenCotroller = TextEditingController();
  var isChecked = false.obs;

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
      /* for (var data in res) {
        if (data.containsKey("action") && data["action"] == "linkConverter") {
          count = data["count"];
        }
      }*/
      count = res['linkConverter'] ?? 0;
      print("count print$count");
      linkConverterController.count.value = count;
      setState(() {});
    }
  }

  void _linkConvert(String link, String coupon) async {
    String? res = await Dartservercotrollers()
        .getShortLink(FirebaseAuth.instance.currentUser!.uid, link, coupon);
    print("res: $res");
    if (res != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Code embedded successfully"),
        backgroundColor: Colors.green,
      ));
      linkController.text = res;
      isChecked.value = false;
      setState(() {
        linkConverterController
            .setLinkConvert(linkConverterController.getLinkConvert() + 1);
        //embedCodeController.setEmbedCode(embedCodeController.getEmbedCode()+1);
      });
      bool shareResult = await Dartservercotrollers().shareLink(
          FirebaseAuth.instance.currentUser!.uid,
          linkController.text,
          whatsappswitchcontroller.getSwitchValue(),
          whatsappswitchcontroller.getSwitchValue(),
          true);
      print("shareResult: $shareResult");

      if (shareResult && whatsappswitchcontroller.getSwitchValue()) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Link shared to whatsapp successfully"),
          backgroundColor: Colors.green,
        ));
        return;
      }
      if (shareResult && telegramswitchcontroller.getSwitchValue()) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Link shared telegram successfully"),
          backgroundColor: Colors.green,
        ));
        return;
      }
      if (!shareResult) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Failed to share"),
          backgroundColor: Colors.red,
        ));
      }

      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("Failed to convert "),
      backgroundColor: Colors.red,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final SwitchController controller =
        Get.put(SwitchController(), tag: "link Checker");
    // final linkController=TextEditingController();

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
                                        Obx(
                                          () {
                                            return Row(
                                              spacing: 10,
                                              children: [
                                                customContainer(
                                                  color: Color(0xFFB1EEBC),
                                                  text: "Total Links Converted",
                                                  count: linkConverterController
                                                      .getLinkConvert()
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
                                                      "${100 - linkConverterController.getLinkConvert()}",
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
                                          },
                                        ),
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
                                            child: Obx(() => Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.start,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    TextField(
                                                      minLines: 3,
                                                      maxLines: 10,
                                                      keyboardType:
                                                          TextInputType
                                                              .multiline,
                                                      textInputAction:
                                                          TextInputAction
                                                              .newline,
                                                      controller:
                                                          linkController,
                                                      decoration:
                                                          InputDecoration(
                                                        border:
                                                            OutlineInputBorder(
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(10),
                                                        ),
                                                        contentPadding:
                                                            EdgeInsets
                                                                .symmetric(
                                                                    vertical:
                                                                        12,
                                                                    horizontal:
                                                                        16),
                                                      ),
                                                    ),
                                                    SizedBox(height: 10),
                                                    if (isChecked.value) ...[
                                                      Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            "Enter bitly access token",
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                            ),
                                                          ),
                                                          SizedBox(height: 5),
                                                          TextField(
                                                            minLines: 3,
                                                            maxLines: 10,
                                                            keyboardType:
                                                                TextInputType
                                                                    .multiline,
                                                            textInputAction:
                                                                TextInputAction
                                                                    .newline,
                                                            controller:
                                                                bitlyTokenCotroller,
                                                            decoration:
                                                                InputDecoration(
                                                              border:
                                                                  OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            10),
                                                              ),
                                                              contentPadding:
                                                                  EdgeInsets.symmetric(
                                                                      vertical:
                                                                          12,
                                                                      horizontal:
                                                                          16),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                    Row(
                                                      children: [
                                                        Checkbox(
                                                          value:
                                                              isChecked.value,
                                                          onChanged: (value) {
                                                            isChecked.value =
                                                                !isChecked
                                                                    .value;
                                                            print(isChecked
                                                                .value);
                                                          },
                                                        ),
                                                        SizedBox(width: 10),
                                                        Flexible(
                                                          child: Text(
                                                            "Check the box if you want to give token manually",
                                                            style: TextStyle(
                                                                fontSize: 16),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ],
                                                ))),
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
                                                            label:
                                                                "Convert Link",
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
                                                              if (linkConverterController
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
                                                              _linkConvert(
                                                                  linkController
                                                                      .text,
                                                                  bitlyTokenCotroller
                                                                      .text);
                                                              // linkConverterController.setLinkConvert(linkConverterController.getLinkConvert()+1);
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
                                                                bitlyTokenCotroller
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
                                        ),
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
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          child: Obx(() => SwitchListTile(
                                                title: Text("Share on WhatsApp",
                                                    style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w500,
                                                        fontSize: 24)),
                                                value: whatsappswitchcontroller
                                                    .isChecked.value,
                                                onChanged: (value) =>
                                                    whatsappswitchcontroller
                                                        .setButton(value),
                                                activeColor: Colors.green,
                                                secondary: IconIcons.whatsapp(
                                                    height: 40, width: 40),
                                              )),
                                        ),
                                        SizedBox(height: 20),
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 8),
                                          child: Card(
                                            color: Colors.blue[50],
                                            elevation: 1,
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(12)),
                                            child: Obx(() => SwitchListTile(
                                                  title: Text(
                                                      "Share on Telegram",
                                                      style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 24)),
                                                  value:
                                                      telegramswitchcontroller
                                                          .isChecked.value,
                                                  onChanged: (value) =>
                                                      telegramswitchcontroller
                                                          .setButton(value),
                                                  activeColor:
                                                      Colors.blueAccent,
                                                  secondary: IconIcons.telegram(
                                                      height: 40, width: 40),
                                                )),
                                          ),
                                        ),
                                      ],
                                    ))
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
