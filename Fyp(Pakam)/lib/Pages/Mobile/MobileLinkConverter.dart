// lib/pages/mobile/MobileLinkConverter.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/CustomButton.dart';
import 'package:fyppakam/components/CustomDrawerMobile.dart';
import 'package:fyppakam/components/customContainer.dart';
import 'package:fyppakam/components/mobileAppBarWidget.dart';
import 'package:fyppakam/components/mobileAppbarIntroWidget.dart';
import 'package:get/get.dart';
import 'package:icon_icons/icon_icons.dart';
import '../../Controller/StatsController.dart';
import '../../Controller/SwitchController.dart';

class MobileLinkConverter extends StatefulWidget {
  const MobileLinkConverter({super.key});

  @override
  State<MobileLinkConverter> createState() => _MobileLinkConverterState();
}

class _MobileLinkConverterState extends State<MobileLinkConverter> {
  // --- STATE AND CONTROLLERS FROM WEBLINKCONVERTER ---
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  final linkConverterController = Get.put(Statscontroller(), tag: "linkConverter");
  final SwitchController whatsappswitchcontroller = Get.put(SwitchController(), tag: "whatsapp_switch");
  final SwitchController telegramswitchcontroller = Get.put(SwitchController(), tag: "telegram_switch");

  final linkController = TextEditingController();
  final bitlyTokenCotroller = TextEditingController();
  var isChecked = false.obs; // For the "manual token" checkbox

  @override
  void initState() {
    super.initState();
    getCount();
  }

  @override
  void dispose() {
    linkController.dispose();
    bitlyTokenCotroller.dispose();
    super.dispose();
  }

  // --- LOGIC AND FUNCTIONS FROM WEBLINKCONVERTER (Unchanged) ---
  void getCount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final res = await Dartservercotrollers().getCountsStats(user.uid);
    if (mounted && res != null) {
      int count = res['linkConverter'] ?? 0;
      linkConverterController.count.value = count;
    }
  }

  void _linkConvert(String link, String coupon) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Not logged in.")));
      return;
    }

    String? res = await Dartservercotrollers().getShortLink(user.uid, link, coupon);

    if (res != null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Link converted successfully"),
        backgroundColor: Colors.green,
      ));
      linkController.text = res;
      isChecked.value = false; // Reset the checkbox

      // Update local count
      linkConverterController.setLinkConvert(linkConverterController.getLinkConvert() + 1);

      // Check if any sharing switch is on
      bool isWhatsappOn = whatsappswitchcontroller.getSwitchValue();
      bool isTelegramOn = telegramswitchcontroller.getSwitchValue();

      if (isWhatsappOn || isTelegramOn) {
        bool shareResult = await Dartservercotrollers().shareLink(
            user.uid,
            linkController.text,
            isWhatsappOn,
            isTelegramOn, // Corrected from your web code which sent whatsapp state for both
            true);

        if (shareResult) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Link shared successfully"),
            backgroundColor: Colors.green,
          ));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Failed to share link"),
            backgroundColor: Colors.red,
          ));
        }
      }
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text("Failed to convert link"),
      backgroundColor: Colors.red,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Standard mobile app bar structure
            Mobileappbarwidget(),
            const SizedBox(height: 5),
            Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
            const SizedBox(height: 24),

            // Stat containers from web version
            Obx(() => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                customContainer(
                  color: const Color(0xFFB1EEBC),
                  text: "Total Links Converted",
                  count: linkConverterController.getLinkConvert().toString(),
                  imagePath: "assets/images/linkIcon.png",
                ),
                customContainer(
                  color: const Color(0xFFEAA982),
                  text: "Remaining Count",
                  count: (100 - linkConverterController.getLinkConvert()).toString(),
                  imagePath: "assets/images/shortnerIcon.png",
                ),
              ],
            )),
            const SizedBox(height: 24),

            // Share switches from web version, adapted for mobile
            _buildShareSwitches(),
            const SizedBox(height: 24),

            // Input fields and checkbox from web version
            _buildInputSection(),
            const SizedBox(height: 20),

            // Buttons from web version
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  // Helper widget to build the share switches section
  Widget _buildShareSwitches() {
    return Column(
      children: [
        Card(
          elevation: 1,
          color: Colors.green[50],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Obx(() => SwitchListTile(
            title: const Text("Share on WhatsApp", style: TextStyle(fontWeight: FontWeight.w500)),
            value: whatsappswitchcontroller.isChecked.value,
            onChanged: (value) => whatsappswitchcontroller.setButton(value),
            activeColor: Colors.green,
            secondary: IconIcons.whatsapp(height: 30, width: 30),
          )),
        ),
        const SizedBox(height: 12),
        Card(
          color: Colors.blue[50],
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Obx(() => SwitchListTile(
            title: const Text("Share on Telegram", style: TextStyle(fontWeight: FontWeight.w500)),
            value: telegramswitchcontroller.isChecked.value,
            onChanged: (value) => telegramswitchcontroller.setButton(value),
            activeColor: Colors.blueAccent,
            secondary: IconIcons.telegram(height: 30, width: 30),
          )),
        ),
      ],
    );
  }

  // Helper widget to build the input text fields and checkbox
  Widget _buildInputSection() {
    return Obx(() => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Enter Link", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(
          minLines: 3,
          maxLines: 5,
          controller: linkController,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          ),
        ),
        const SizedBox(height: 10),
        if (isChecked.value) ...[
          const Text("Enter Bitly Access Token (Optional)", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          TextField(
            minLines: 2,
            maxLines: 4,
            controller: bitlyTokenCotroller,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            ),
          ),
        ],
        Row(
          children: [
            Checkbox(
              value: isChecked.value,
              onChanged: (value) {
                isChecked.value = !isChecked.value;
              },
            ),
            const Flexible(child: Text("Provide Bitly token manually"))
          ],
        ),
      ],
    ));
  }

  // Helper widget to build the action buttons (Convert, Refresh, Copy)
  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.refresh, size: 30),
              tooltip: "Clear text",
              onPressed: () {
                linkController.clear();
                bitlyTokenCotroller.clear();
              },
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 30),
              tooltip: "Copy to clipboard",
              onPressed: () {
                if (linkController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Nothing to copy"),
                    backgroundColor: Colors.red,
                  ));
                } else {
                  Clipboard.setData(ClipboardData(text: linkController.text));
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Copied to clipboard"),
                    backgroundColor: Colors.green,
                  ));
                }
              },
            ),
          ],
        ),
        Custombutton(
          label: "Convert Link",
          radius: 20,
          onPressed: () {
            if (linkController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text("Text field is empty"),
                backgroundColor: Colors.red,
              ));
              return;
            }
            if (linkConverterController.getLinkConvert() >= 100) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text("You have reached your conversion limit"),
                backgroundColor: Colors.red,
              ));
              return;
            }
            _linkConvert(linkController.text, bitlyTokenCotroller.text);
          },
        ),

      ],
    );
  }
}