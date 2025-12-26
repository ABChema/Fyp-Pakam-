import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:icon_icons/icon_icons.dart';

import '../../Controller/StatsController.dart';
import '../../Controller/SwitchController.dart';
import '../../Services/DartService/dartServerCotrollers.dart';
import '../../components/CustomButton.dart';
import '../../components/CustomDrawerMobile.dart';
import '../../components/customContainer.dart';
import '../../components/mobileAppBarWidget.dart';
import '../../components/mobileAppbarIntroWidget.dart';

class Mobilesharelink extends StatefulWidget {
  const Mobilesharelink({super.key});

  @override
  State<Mobilesharelink> createState() => _MobilesharelinkState();
}

class _MobilesharelinkState extends State<Mobilesharelink> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // 1. All state management controllers from the web version
  final User? user = FirebaseAuth.instance.currentUser;
  final SwitchController whatsappswitchcontroller =
      Get.put(SwitchController(), tag: "whatsapp-switch");
  final SwitchController telegramswitchcontroller =
      Get.put(SwitchController(), tag: "telegram-switch");
  final shareLinkController = Get.put(Statscontroller(), tag: "shareLink");

  // Two text controllers as required by the logic
  late final TextEditingController detailController;
  late final TextEditingController linkController;

  @override
  void initState() {
    super.initState();
    // 2. Initialize controllers and fetch data
    detailController = TextEditingController();
    linkController = TextEditingController();
    getCount();
  }

  @override
  void dispose() {
    detailController.dispose();
    linkController.dispose();
    super.dispose();
  }

  // 3. Copied data fetching logic from the web version
  void getCount() async {
    if (user == null) return;
  final res = await Dartservercotrollers().getCountsStats(user!.uid);
    if (mounted && res != null) {
      int count = 0;
    count=res['shareLink']??0;
    print("count: $count");
      shareLinkController.count.value = count;
    }
  }

  // 4. Copied API call logic from the web version
  void _callShareLink(bool isWhatsApp, bool isTelegram, String text,
      String link, BuildContext context) async {
    try {
      if (user == null) throw Exception("User is not logged in");

      if (shareLinkController.count.value >= 100) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("No more links can be shared"),
            backgroundColor: Colors.red));
        return;
      }
      if (!isWhatsApp && !isTelegram) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Please select at least one platform to share on."),
            backgroundColor: Colors.orange));
        return;
      }

      String finalMessage = "$text\n$link";

      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => Center(child: CircularProgressIndicator()));

      bool res = await Dartservercotrollers()
          .shareLink(user!.uid, finalMessage, isWhatsApp, isTelegram,false);

      Navigator.pop(context); // Close loading dialog

      if (res) {
        shareLinkController.setShareLink(shareLinkController.count.value + 1);
        detailController.clear();
        linkController.clear();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              res ? "Message sent successfully" : "Failed to send message"),
          backgroundColor: res ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      if (Navigator.of(context).canPop()) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: Colors.red),
      );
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Mobileappbarwidget(),
              SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              SizedBox(height: MediaQuery.of(context).size.height * 0.05),

              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      customContainer(
                        color: Color(0xFFB1EEBC),
                        text: "Total use counts",
                        count: "${shareLinkController.count.value}",
                        imagePath: "assets/images/linkIcon.png",
                      ),
                      customContainer(
                        color: Color(0xFFEAA982),
                        text: "Remaining Count",
                        count: "${100 - shareLinkController.count.value}",
                        imagePath: "assets/images/shortnerIcon.png",
                      ),
                    ],
                  )),
              SizedBox(height: 24),
              // 7. Beautiful and intuitive switch UI for mobile
              Text("Select Platforms to Share On",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 10),
              Card(
                elevation: 1,
                color: Colors.green[50],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Obx(() => SwitchListTile(
                  title: Text("Share on WhatsApp",
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  value: whatsappswitchcontroller.isChecked.value,
                  onChanged: (value) =>
                      whatsappswitchcontroller.setButton(value),
                  activeColor: Colors.green,
                  secondary: IconIcons.whatsapp(height: 30,width: 30),
                )),
              ),
              SizedBox(height: 8),
              Card(
                elevation: 1,
                color: Colors.blue[50],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Obx(() => SwitchListTile(
                  title: Text("Share on Telegram",
                      style: TextStyle(fontWeight: FontWeight.w500)),
                  value: telegramswitchcontroller.isChecked.value,
                  onChanged: (value) =>
                      telegramswitchcontroller.setButton(value),
                  activeColor: Colors.blueAccent,
                  secondary: IconIcons.telegram(height: 30,width: 30),
                )),
              ),
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0,horizontal: 8),
                child: Text("Enter Message",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              TextField(
                controller: detailController,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                    hintText: "Your message goes here...",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10))),
              ),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0,horizontal: 8),
                child: Text("Enter Link",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
              TextField(
                controller: linkController,
                decoration: InputDecoration(
                    hintText: "https://example.com",
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10))),
              ),
              SizedBox(height: 24),

              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(Icons.refresh, size: 30),
                        tooltip: "Clear All Fields",
                        onPressed: () {
                          detailController.clear();
                          linkController.clear();
                        },
                      ),
                      SizedBox(width: 8),
                      IconButton(
                        icon: Icon(Icons.copy, size: 30),
                        tooltip: "Copy Message & Link",
                        onPressed: () {
                          final textToCopy =
                          "${detailController.text}\n${linkController.text}"
                              .trim();
                          if (textToCopy.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Nothing to copy"),
                                backgroundColor: Colors.red));
                          } else {
                            Clipboard.setData(ClipboardData(text: textToCopy));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("Copied to clipboard"),
                                backgroundColor: Colors.green));
                          }
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Custombutton(
                    label: "Share Link",
                    radius: 20,
                    onPressed: () {
                      if (detailController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("Message field is empty"),
                            backgroundColor: Colors.red));
                        return;
                      }
                      if (linkController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text("Link field is empty"),
                            backgroundColor: Colors.red));
                        return;
                      }
                      _callShareLink(
                        whatsappswitchcontroller.isChecked.value,
                        telegramswitchcontroller.isChecked.value,
                        detailController.text,
                        linkController.text,
                        context,
                      );
                    },
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
