import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Pages/web/WebManage.dart';
import 'package:fyppakam/Services/DartService/Whatsapp.dart';
import 'package:fyppakam/components/WebSideBar.dart';
import 'package:get/get.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/customContainer.dart';

class Websocail extends StatelessWidget {
  Websocail({super.key});
  User?user =FirebaseAuth.instance.currentUser;
  //bool isWhatsAppAdded=false;
  void _showDialogBOX(BuildContext context) {
    final StreamController<String> qrStreamController = StreamController<String>();
    Timer? timer;
    void startGeneratingQR() {
      timer = Timer.periodic(const Duration(seconds: 5), (_) async {
        final url = "http://192.168.150.48:5000/proxy-qr/?userId=${user!.uid}&t=${DateTime.now().millisecondsSinceEpoch}";

        try {
          final response = await http.get(Uri.parse(url));
          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            qrStreamController.add(url);
          } else {
            // QR not found anymore → consider as connected
            qrStreamController.add('connected');
            timer?.cancel();
          }
        } catch (e) {
          // Server not reachable or other error
          qrStreamController.add('error');
          timer?.cancel();
        }
      });
    }


    startGeneratingQR();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text("Scan QR Code from your Mobile"),
          content: StreamBuilder<String>(
            stream: qrStreamController.stream,
            builder: (context, snapshot) {
              final qrUrl = snapshot.data;
              if (qrUrl == 'connected') {
                return const Text(
                  "User connected to WhatsApp successfully.",
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                );
              }
              if (qrUrl == 'error') {
                return const Text(
                  "Failed to load QR code.\nPlease check server status.",
                  style: TextStyle(color: Colors.red),
                );
              }

              if (qrUrl == null) {
                return  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator( strokeWidth: 4,));
              }

              return Image.network(
                qrUrl,
               // fit: BoxFit.contain,
                key: ValueKey(qrUrl),
                errorBuilder: (context, error, stackTrace) {
                  return const Text(
                    "⚠️ Error displaying QR code.",
                    style: TextStyle(color: Colors.red),
                  );
                },
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                qrStreamController.close();
                timer?.cancel();
                Navigator.of(context).pop();
              },
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    FirebaseAuth auth = FirebaseAuth.instance;
    User?user = auth.currentUser;
    return Scaffold(
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        // Adding margin for the main body
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AppBar
            DesktopandWebappbarwidget(),
            SizedBox(height: 20),

            // Row to split Sidebar and Contents
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Sidebar with scrollable content
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: MediaQuery
                          .of(context)
                          .size
                          .height * 0.85,
                      padding: EdgeInsets.only(left: 5, right: 5, top: 10,),
                      margin: EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              width: 1
                          )
                      ),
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
                      height: MediaQuery
                          .of(context)
                          .size
                          .height * 0.85,
                      margin: EdgeInsets.only(bottom: 5),
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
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
                                SizedBox(
                                    width: MediaQuery
                                        .of(context)
                                        .size
                                        .width * 0.4,
                                    // color: Colors.black,

                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment
                                          .start,
                                      crossAxisAlignment:
                                      CrossAxisAlignment.center,
                                      children: [
                                        Row(
                                          spacing: 30,
                                          children: [
                                            customContainer(
                                              color: Color(0xFFB7D3DF),
                                              text: "Total Telegram Channels",
                                              count: "10",
                                              imagePath:
                                              "assets/images/telegramIcon.png",
                                              isDesktop: true,
                                              height: MediaQuery
                                                  .of(context)
                                                  .size
                                                  .height * 0.25,
                                              width: MediaQuery
                                                  .of(context)
                                                  .size
                                                  .width * 0.15,
                                            ),
                                            customContainer(
                                              color: Color(0xFFB1EEBC),
                                              text: "Total WhatsApp Group",
                                              count: "5",
                                              imagePath:
                                              "assets/images/whatsappIcon.png",
                                              height: MediaQuery
                                                  .of(context)
                                                  .size
                                                  .height * 0.25,
                                              width: MediaQuery
                                                  .of(context)
                                                  .size
                                                  .width * 0.15,
                                              isDesktop: true,
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 50,
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment
                                              .start,
                                          children: [
                                            InkWell(
                                              onTap: () async {
                                                if (user?.uid != null) {
                                                  final qrUrl = await Whatsapp()
                                                      .getQrCode(user!.uid);

                                                  if(qrUrl['url']!=null&&qrUrl['url'].startsWith('http')){
                                                    _showDialogBOX(context);
                                                  }
                                                  print(
                                                      'QR URL: $qrUrl'); // This should now print
                                                } else {
                                                  print("Please login first");
                                                }
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 30,
                                                    vertical: 10),
                                                decoration: BoxDecoration(
                                                    color: Color(0xFF89E469),
                                                    border: Border.all(
                                                        width: 1),
                                                    borderRadius:
                                                    BorderRadius.circular(
                                                        15)),
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.add),
                                                    SizedBox(width: 5,),
                                                    Text(
                                                      "Add whatsApp",
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                          FontWeight.w500),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 30,
                                            ),
                                            InkWell(
                                              onTap: () {
                                                print("Clcik on Telegram");
                                              },
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 30,
                                                    vertical: 10),
                                                decoration: BoxDecoration(
                                                    color: Color(0xFF9DD6EE),
                                                    border: Border.all(
                                                        width: 1),
                                                    borderRadius:
                                                    BorderRadius.circular(
                                                        15)),
                                                child: Row(
                                                  children: [
                                                    Icon(Icons.add),
                                                    SizedBox(width: 5,),
                                                    Text(
                                                      "Add Telegram",
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight:
                                                          FontWeight.w500),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 50,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            Get.to(Webmanage());
                                          },
                                          child: Container(
                                            width: MediaQuery
                                                .of(context)
                                                .size
                                                .width * 0.3,
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 10),
                                            decoration: BoxDecoration(
                                                color: Color(0xFFE6E9A3),
                                                border: Border.all(
                                                    width: 1
                                                ),
                                                borderRadius: BorderRadius
                                                    .circular(15)
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment
                                                  .spaceEvenly,
                                              children: [
                                                Icon(Icons.mode_edit_outlined),
                                                Text(
                                                  "Manage Groups And Channels",
                                                  style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight
                                                          .w500
                                                  ),),
                                              ],
                                            ),
                                          ),
                                        ),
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

