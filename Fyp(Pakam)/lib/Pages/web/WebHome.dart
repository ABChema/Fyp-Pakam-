import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/BarChartComponent.dart';
import 'package:fyppakam/components/WebSideBar.dart';

import '../../Services/DartService/Telegram.dart';
import '../../Services/DartService/Whatsapp.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/customContainer.dart';

class Webhome extends StatefulWidget {
  const Webhome({super.key});

  @override
  State<Webhome> createState() => _WebhomeState();
}

class _WebhomeState extends State<Webhome> {
 int wGroupLength=0;
 int tGroupLength=0;
 int tLinkConvert=0;
  @override
  void initState() {

    super.initState();
    _setData();
  }

  void _setData()async{

    //get whatsapp groups
    final wRes=await Whatsapp().getGroups(FirebaseAuth.instance.currentUser!.uid);
    if(wRes!=null){
       wGroupLength=wRes['readGroups'].length??0;

    }
    //get telegram groups
    final tRes=await Telegram().getGroups(FirebaseAuth.instance.currentUser!.uid);
    if(tRes!=null){
      tGroupLength=tRes['readGroups'].length??0;
    }
    //get ConvertLinkRes
    final cRes=await Dartservercotrollers().getCountsStats(FirebaseAuth.instance.currentUser!.uid);
    if(cRes!=null){
      tLinkConvert=cRes['linkConverter']??0;
    }
    print("result: $wGroupLength,$tGroupLength,$tLinkConvert");
    setState(() {
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AppBar
            const DesktopandWebappbarwidget(),
            const SizedBox(height: 20), // Space between AppBar and main content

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
                      padding: const EdgeInsets.only(left: 5, right: 5, top: 10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1)),
                      child: const SingleChildScrollView(
                        child: Websidebar(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20), // Space between Sidebar and Content

                  // Right Content wrapped in SingleChildScrollView for vertical scrolling
                  Expanded(
                    flex: 8,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      margin: const EdgeInsets.only(bottom: 5),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1)),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical, // Allows vertical scrolling
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const DesktopandWebappbarintrowidget(), // Intro section for the right content
                            const SizedBox(height: 20), // Space between intro and custom containers

                            // Horizontal scrollable section for stats (containers)
                            // IMPORTANT: The Row now uses `spacing` from a Wrap or manually added SizedBoxes
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  customContainer(
                                    color: const Color(0xFFEEF0AE),
                                    text: "Total links Converted",
                                    count: "$tLinkConvert",
                                    imagePath: "assets/images/linkIcon.png",
                                    height: MediaQuery.of(context).size.height * 0.25,
                                    width: MediaQuery.of(context).size.width * 0.15,
                                    isDesktop: true,
                                  ),
                                  const SizedBox(width: 10), // Spacing
                                  customContainer(
                                    color: const Color(0xFFB7D3DF),
                                    text: "Total Telegrams channels",
                                    count: "$tGroupLength",
                                    imagePath: "assets/images/telegramIcon.png",
                                    height: MediaQuery.of(context).size.height * 0.25,
                                    width: MediaQuery.of(context).size.width * 0.15,
                                    isDesktop: true,
                                  ),
                                  const SizedBox(width: 10), // Spacing
                                  customContainer(
                                    color: const Color(0xFFB1EEBC),
                                    text: "Total WhatsApp groups",
                                    count: "$wGroupLength",
                                    imagePath: "assets/images/whatsappIcon.png",
                                    height: MediaQuery.of(context).size.height * 0.25,
                                    width: MediaQuery.of(context).size.width * 0.15,
                                    isDesktop: true,
                                  ),
                                  const SizedBox(width: 10), // Spacing
                                  customContainer(
                                    color: const Color(0xFFE3BDA5),
                                    text: "Total Bitly",
                                    count: "5",
                                    imagePath: "assets/images/bitlyIcon.png",
                                    height: MediaQuery.of(context).size.height * 0.25,
                                    width: MediaQuery.of(context).size.width * 0.15,
                                    isDesktop: true,
                                  ),
                                  const SizedBox(width: 10), // Spacing
                                  customContainer(
                                    color: const Color(0xFFB7D3DF),
                                    text: "Total Links auto-shared",
                                    count: "5",
                                    imagePath: "assets/images/autoSharedIcon.png",
                                    height: MediaQuery.of(context).size.height * 0.25,
                                    width: MediaQuery.of(context).size.width * 0.15,
                                    isDesktop: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),

                            // --- SIMPLE BAR CHART ---
                            const Text(
                              "Weekly Activity",
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 20),
                            Barchartcomponent(),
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



