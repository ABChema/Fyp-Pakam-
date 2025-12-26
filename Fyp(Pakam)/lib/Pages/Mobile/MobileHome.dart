import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/Services/DartService/Telegram.dart';
import 'package:fyppakam/Services/DartService/Whatsapp.dart';
import 'package:fyppakam/components/BarChartComponent.dart'; // <-- IMPORT the chart
import 'package:fyppakam/components/CustomDrawerMobile.dart';
import 'package:fyppakam/components/customContainer.dart';
import 'package:fyppakam/components/mobileAppBarWidget.dart';
import 'package:fyppakam/components/mobileAppbarIntroWidget.dart';

// 1. Converted to a StatefulWidget
class Mobilehome extends StatefulWidget {
  const Mobilehome({super.key});

  @override
  State<Mobilehome> createState() => _MobilehomeState();
}

class _MobilehomeState extends State<Mobilehome> {
  // Create a GlobalKey for the Scaffold inside the State
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // 2. Copied state variables from Webhome
  int wGroupLength = 0;
  int tGroupLength = 0;
  int tLinkConvert = 0;
  bool _isLoading = true; // Added for a better user experience

  @override
  void initState() {
    super.initState();
    _setData(); // Fetch data when the widget is first created
  }

  // 3. Copied data fetching logic from Webhome
  void _setData() async {
    // get whatsapp groups
    final wRes = await Whatsapp().getGroups(FirebaseAuth.instance.currentUser!.uid);
    if (wRes != null && mounted) {
      wGroupLength = wRes['readGroups']?.length ?? 0;
    }
    //get telegram groups
    final tRes = await Telegram().getGroups(FirebaseAuth.instance.currentUser!.uid);
    if (tRes != null && mounted) {
      tGroupLength = tRes['readGroups']?.length ?? 0;
    }
    //get ConvertLinkRes
    final cRes = await Dartservercotrollers().getCountsStats(FirebaseAuth.instance.currentUser!.uid);
    if (cRes != null && mounted) {
      tLinkConvert = cRes['linkConverter'] ?? 0;
    }

    // Update the UI after fetching all data
    if (mounted) {
      setState(() {
        _isLoading = false; // Turn off the loading indicator
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.only(left: 8, right: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Mobileappbarwidget(),
              const SizedBox(height: 5),
              Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
              const SizedBox(height: 15),

              // 4. Use a loading indicator while data is being fetched
              _isLoading
                  ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(),
                  ))
                  : _buildDashboardContent(), // Show content when loaded
            ],
          ),
        ),
      ),
    );
  }

  /// A helper method to build the main content to keep the build method clean
  Widget _buildDashboardContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Horizontal scrollable stats row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              // 5. Replaced hardcoded counts with dynamic state variables
              customContainer(
                color: const Color(0xFFEEF0AE),
                text: "Total links Converted",
                count: "$tLinkConvert", // DYNAMIC DATA
                imagePath: "assets/images/linkIcon.png",
              ),
              const SizedBox(width: 5),
              customContainer(
                color: const Color(0xFFB7D3DF),
                text: "Total Telegrams channels",
                count: "$tGroupLength", // DYNAMIC DATA
                imagePath: "assets/images/telegramIcon.png",
              ),
              const SizedBox(width: 5),
              customContainer(
                color: const Color(0xFFB1EEBC),
                text: "Total WhatsApp groups",
                count: "$wGroupLength", // DYNAMIC DATA
                imagePath: "assets/images/whatsappIcon.png",
              ),
              const SizedBox(width: 5),
              customContainer(
                color: const Color(0xFFE3BDA5),
                text: "Total Bitly",
                count: "5", // Hardcoded as in Webhome
                imagePath: "assets/images/bitlyIcon.png",
              ),
              const SizedBox(width: 5),
              customContainer(
                color: const Color(0xFFB7D3DF),
                text: "Total Links auto-shared",
                count: "5", // Hardcoded as in Webhome
                imagePath: "assets/images/autoSharedIcon.png",
              ),
            ],
          ),
        ),
        const SizedBox(height: 25),

        // 6. Replaced static images with the live BarChartComponent
        const Text(
          "Weekly Activity",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        SingleChildScrollView(child:  Barchartcomponent(barSize: 40.0,transform: true,)), // DYNAMIC CHART
      ],
    );
  }
}