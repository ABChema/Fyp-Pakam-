import 'dart:async';
import 'package:fyppakam/components/DekstopSidebar.dart';
import 'package:get/get.dart';
import 'package:http/http.dart ' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../Controller/SwitchControllers.dart';
import '../../Controller/whatsAppController.dart';
import '../../Services/DartService/Whatsapp.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/customContainer.dart';

class Desktopwhatsapp extends StatefulWidget {
  const Desktopwhatsapp({super.key});

  @override
  State<Desktopwhatsapp> createState() => _DesktopwhatsappState();
}


class _DesktopwhatsappState extends State<Desktopwhatsapp> {
  // Controllers for managing groups
  bool readGroupsConfirmed = false;
  bool sendGroupsConfirmed = false;
  late final whatsAppGroupController allGroupsController; // For all available groups
  late final SwitchControllers readSwitchController;
  late final SwitchControllers sendSwitchController;

  // Selected groups lists
  List<Map<String, dynamic>> readSelectedGroups = [];
  List<Map<String, dynamic>> sendSelectedGroups = [];

  // Search controllers
  TextEditingController readSearchController = TextEditingController();
  TextEditingController sendSearchController = TextEditingController();

  // Available groups from search
  List<Map<String, dynamic>> readSearchResults = [];
  List<Map<String, dynamic>> sendSearchResults = [];

  User? user = FirebaseAuth.instance.currentUser;
  var isWhatsAppLogin = false.obs;
  var groupLength = 0.obs;
  bool _isDialogShowing = false;

  void _showDialogBOX(BuildContext context) async {
    if (_isDialogShowing) return;
    _isDialogShowing = true;
    final StreamController<String> qrStreamController = StreamController<String>();
    Timer? qrTimer;
    Timer? statusTimer;
    bool isDialogClosed = false;
    bool hasStartedCheckingStatus = false;

    void dispose() {
      if (!qrStreamController.isClosed) qrStreamController.close();
      qrTimer?.cancel();
      statusTimer?.cancel();
      isDialogClosed = true;
      _isDialogShowing = false;
    }

    void startCheckingStatus(BuildContext dialogContext) {
      statusTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
        if (isDialogClosed) {
          statusTimer?.cancel();
          return;
        }

        try {
          bool? isLoggedIn = await Whatsapp().checkWhatsAppLogin(user!.uid);

          if (isLoggedIn == true) {
            print("Login Successful");

            setState(() {
              isWhatsAppLogin.value = true;
            });

            await Future.delayed(const Duration(seconds: 2));
            fetchgroups();
            // Fetch previously selected groups after login
            //await fetchPreviouslySelectedGroups();

            statusTimer?.cancel();

            if (!qrStreamController.isClosed) {
              qrStreamController.add('connected');
            }

            Future.delayed(const Duration(seconds: 2), () {
              if (!qrStreamController.isClosed && !isDialogClosed) {
                dispose();
                if (Navigator.canPop(dialogContext)) {
                  try {
                    Navigator.of(dialogContext).pop();
                  } catch (_) {}
                }
              }
            });
          }
        } catch (e) {
          print("Error while checking status: $e");
          statusTimer?.cancel();
          if (!qrStreamController.isClosed) {
            qrStreamController.add('error');
          }
        }
      });
    }

    void startGeneratingQR(BuildContext dialogContext) {
      qrTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
        if (isDialogClosed) {
          qrTimer?.cancel();
          return;
        }
        final qrUrl = "http://127.0.0.1:5000/proxy-qr/?userId=${user!.uid}&t=${DateTime.now().millisecondsSinceEpoch}";

        try {
          final response = await http.get(Uri.parse(qrUrl));
          if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
            if (!qrStreamController.isClosed) {
              if (!hasStartedCheckingStatus) {
                hasStartedCheckingStatus = true;
                startCheckingStatus(dialogContext);
              }
              qrStreamController.add(qrUrl);
            }
          } else {
            if (!qrStreamController.isClosed) {
              qrStreamController.add('checking_status');
            }
            qrTimer?.cancel();
          }
        } catch (e) {
          if (!qrStreamController.isClosed) {
            qrStreamController.add('error');
          }
          qrTimer?.cancel();
        }
      });
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        startGeneratingQR(dialogContext);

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
                  "Failed to load QR code or check status.\nPlease check server status.",
                  style: TextStyle(color: Colors.red),
                );
              }
              if (qrUrl == 'checking_status') {
                return const Text(
                  "Waiting for user to scan the QR code...",
                  style: TextStyle(color: Colors.orange),
                );
              }
              if (qrUrl == null) {
                return const Text(
                  "Please wait, generating QR code for you...",
                  style: TextStyle(color: Colors.green),
                );
              }

              return Center(
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.network(
                    qrUrl,
                    fit: BoxFit.contain,
                    key: ValueKey(qrUrl),
                    errorBuilder: (context, error, stackTrace) {
                      return const Text(
                        "⚠️ Error displaying QR code.",
                        style: TextStyle(color: Colors.red),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                dispose();
                if (Navigator.canPop(dialogContext)) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  void fetchgroups() async {
    try {
      final groups = await Whatsapp().getWhatsappgroup(user!.uid);
      groupLength.value = groups.length;

      // Initialize the all groups controller
      allGroupsController.initialize(groups);

      print("Fetched ${groups.length} groups");
      setState(() {});
    } catch (e) {
      print("Error fetching groups: $e");
      groupLength.value = 0;
      setState(() {});
    }
  }

  // Fetch previously selected groups from server

  Future<void> fetchPreviouslySelectedGroups() async {
    try {
      // Fetch groups data from server
      final response = await Whatsapp().getGroups(user!.uid);
      print("Full API response: $response");

      setState(() {
        // Process read groups
        if (response != null && response['readGroups'] != null) {
          List<dynamic> readGroupsData = response['readGroups'];
          readSelectedGroups = readGroupsData.map((group) => {
            'id': group['id'],
            'name': group['name'],
            'state': group['state'],
          }).toList().cast<Map<String, dynamic>>();

          // Initialize switches based on the groups from server
          readSwitchController.initializeSwitches(readSelectedGroups.length);
          for (int i = 0; i < readSelectedGroups.length; i++) {
            bool switchState = readSelectedGroups[i]['state'] ?? false;
            readSwitchController.setButton(i, switchState);
          }

          // Mark as confirmed since data is loaded from server
          readGroupsConfirmed = readSelectedGroups.isNotEmpty;

          print("Loaded read groups: ${readSelectedGroups.length}");
        } else {
          readSelectedGroups = [];
          readSwitchController.initializeSwitches(0);
          readGroupsConfirmed = true; // No groups to confirm
        }

        // Process send groups
        if (response != null && response['sendGroups'] != null) {
          List<dynamic> sendGroupsData = response['sendGroups'];
          sendSelectedGroups = sendGroupsData.map((group) => {
            'id': group['id'],
            'name': group['name'],
            'state': group['state'],
          }).toList().cast<Map<String, dynamic>>();

          // Initialize switches based on the groups from server
          sendSwitchController.initializeSwitches(sendSelectedGroups.length);
          for (int i = 0; i < sendSelectedGroups.length; i++) {
            bool switchState = sendSelectedGroups[i]['state'] ?? false;
            sendSwitchController.setButton(i, switchState);
          }

          // Mark as confirmed since data is loaded from server
          sendGroupsConfirmed = sendSelectedGroups.isNotEmpty;

          print("Loaded send groups: ${sendSelectedGroups.length}");
        } else {
          sendSelectedGroups = [];
          sendSwitchController.initializeSwitches(0);
          sendGroupsConfirmed = true; // No groups to confirm
        }
      });

      print("Previously selected read groups: ${readSelectedGroups.length}");
      print("Previously selected send groups: ${sendSelectedGroups.length}");
      print("Read groups confirmed: $readGroupsConfirmed");
      print("Send groups confirmed: $sendGroupsConfirmed");

    } catch (e) {
      print("Error fetching previously selected groups: $e");
      // Initialize empty lists and controllers in case of error
      setState(() {
        readSelectedGroups = [];
        sendSelectedGroups = [];
        readSwitchController.initializeSwitches(0);
        sendSwitchController.initializeSwitches(0);
        // Set as confirmed since there are no groups
        readGroupsConfirmed = true;
        sendGroupsConfirmed = true;
      });
    }
  }
  // Save selected groups to server

  Future<void> saveSelectedGroupsToServer() async {
    try {
      // Prepare read groups data with current switch states
      List<Map<String, dynamic>> readGroupsToSave = [];
      for (int i = 0; i < readSelectedGroups.length; i++) {
        Map<String, dynamic> groupData = Map.from(readSelectedGroups[i]);
        groupData['state'] = readSwitchController.getSwitchValue(i);
        readGroupsToSave.add(groupData);
      }

      // Prepare send groups data with current switch states
      List<Map<String, dynamic>> sendGroupsToSave = [];
      for (int i = 0; i < sendSelectedGroups.length; i++) {
        Map<String, dynamic> groupData = Map.from(sendSelectedGroups[i]);
        groupData['state'] = sendSwitchController.getSwitchValue(i);
        sendGroupsToSave.add(groupData);
      }

      // Save to server

      final res = await Whatsapp().storeGroups(user!.uid,readGroupsToSave,sendGroupsToSave);

      if (res ==true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Groups saved successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        print("Groups saved successfully to server");
      } else {
        throw Exception("Failed to save groups to server");
      }
    } catch (e) {
      print("Error saving groups to server: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error saving groups. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  // Search function for groups
  void searchGroups(String query, bool isReadSection) {
    if (query.isEmpty) {
      setState(() {
        if (isReadSection) {
          readSearchResults = [];
        } else {
          sendSearchResults = [];
        }
      });
      return;
    }

    // Use the controller's filter method to get filtered results
    allGroupsController.filterGroups(query);

    setState(() {
      if (isReadSection) {
        readSearchResults = List.from(allGroupsController.filteredGroups);
      } else {
        sendSearchResults = List.from(allGroupsController.filteredGroups);
      }
    });
  }

  void addGroupToSelected(Map<String, dynamic> group, bool isReadSection) {
    setState(() {
      if (isReadSection) {
        readGroupsConfirmed=false;
        // Check if group is not already added
        if (!readSelectedGroups.any((g) => g["id"] == group["id"])) {
          // Add group with default state as false
          Map<String, dynamic> groupWithState = Map.from(group);
          groupWithState['state'] = false;
          readSelectedGroups.add(groupWithState);
          // Update switches for new group
          readSwitchController.updateSwitchesForGroups(readSelectedGroups.length);
        }
        readSearchResults = [];
        readSearchController.clear();
        allGroupsController.clearSearch();
      } else {
        // Check if group is not already added
        sendGroupsConfirmed = false;  // ← Change this line from readGroupsConfirmed to sendGroupsConfirmed
        if (!sendSelectedGroups.any((g) => g["id"] == group["id"])) {
          // Add group with default state as false
          Map<String, dynamic> groupWithState = Map.from(group);
          groupWithState['state'] = false;
          sendSelectedGroups.add(groupWithState);
          // Update switches for new group
          sendSwitchController.updateSwitchesForGroups(sendSelectedGroups.length);
        }
        sendSearchResults = [];
        sendSearchController.clear();
        allGroupsController.clearSearch();
      }
    });
  }
  // Remove group from selected list
  void removeGroupFromSelected(int index, bool isReadSection) {
    setState(() {
      if (isReadSection) {
        readGroupsConfirmed = false;
        readSelectedGroups.removeAt(index);
        readSwitchController.removeSwitchAt(index);
        print("Group is deleted from read Api will call here");
        print(readSelectedGroups);
      } else {
        sendGroupsConfirmed = false;
        sendSelectedGroups.removeAt(index);
        sendSwitchController.removeSwitchAt(index);
        print("Group is deleted from send Api will call here");
        print(sendSelectedGroups);
      }


    });
  }


  void getConfirmedGroups(bool isReadSection) {
    List<Map<String, dynamic>> allGroups = []; // Changed from confirmedGroups to allGroups
    List<Map<String, dynamic>> sourceList = isReadSection ? readSelectedGroups : sendSelectedGroups;
    SwitchControllers switchController = isReadSection ? readSwitchController : sendSwitchController;

    // Include ALL groups with their current switch states (both true and false)
    for (int i = 0; i < sourceList.length; i++) {
      Map<String, dynamic> groupWithState = Map.from(sourceList[i]);
      groupWithState['state'] = switchController.getSwitchValue(i); // This will be true or false
      allGroups.add(groupWithState);
    }

    print("All groups for ${isReadSection ? 'reading' : 'sending'}: ${allGroups.length}");

    // Separate for logging purposes
    var enabledGroups = allGroups.where((group) => group['state'] == true).toList();
    var disabledGroups = allGroups.where((group) => group['state'] == false).toList();

    print("Enabled groups: ${enabledGroups.length}");
    print("Disabled groups: ${disabledGroups.length}");
    print("All groups data: $allGroups");

    // Save ALL groups to server (both enabled and disabled)
    // You can uncomment this when you're ready to use server saving
    saveSelectedGroupsToServer();

    // ADD THIS PART:
    // Mark as confirmed after saving
    setState(() {
      if (isReadSection) {
        readGroupsConfirmed = true;
      } else {
        sendGroupsConfirmed = true;
      }
    });
  }
  @override
  void initState() {
    super.initState();
    initializeWhatsAppData();
  }

  void initializeWhatsAppData() async {
    allGroupsController = Get.put(whatsAppGroupController(), tag: 'allGroups');
    readSwitchController = Get.put(SwitchControllers(), tag: "WhatsAPPReadGroups");
    sendSwitchController = Get.put(SwitchControllers(), tag: "WhatsAPPSendGroups");

    isWhatsAppLogin.value = await Whatsapp().checkWhatsAppLogin(user!.uid) ?? false;
    if (isWhatsAppLogin.value == true && user != null) {
      fetchgroups();
      // Fetch previously selected groups when initializing
      await fetchPreviouslySelectedGroups();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DesktopandWebappbarwidget(),
            SizedBox(height: 20),

            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Sidebar
                  Expanded(
                    flex: 2,
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.85,
                      padding: EdgeInsets.only(left: 5, right: 5, top: 10),
                      margin: EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(width: 1)),
                      child: SingleChildScrollView(child: Desktopsidebar()),
                    ),
                  ),
                  SizedBox(width: 20),

                  // Right Content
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DesktopandWebappbarintrowidget(),
                            SizedBox(height: 20),

                            // Stats row
                            Row(
                              spacing: 30,
                              children: [
                                customContainer(
                                  color: Color(0xFFB1EEBC),
                                  text: "Total WhatsApp Group",
                                  count: "${groupLength.value}",
                                  imagePath: "assets/images/whatsappIcon.png",
                                  height: MediaQuery.of(context).size.height * 0.25,
                                  width: MediaQuery.of(context).size.width * 0.15,
                                  isDesktop: true,
                                ),
                                SizedBox(width: 50),
                              ],
                            ),
                            SizedBox(height: 50),

                            // Login/logout section
                            isWhatsAppLogin == false
                                ? _buildLoginButton()
                                : _buildLogoutSection(),
                            SizedBox(height: 20),

                            // Read Groups Section
                            _buildGroupsSection(
                              title: "Groups to Read Messages From",
                              isReadSection: true,
                            ),

                            SizedBox(height: 40),

                            // Send Groups Section
                            _buildGroupsSection(
                              title: "Groups to Send Messages To",
                              isReadSection: false,
                            ),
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

  Widget _buildLoginButton() {
    return Row(
      children: [
        InkWell(
          onTap: () async {
            if (user?.uid != null) {
              final qrUrl = await Whatsapp().getQrCode(user!.uid);
              if (qrUrl['url'] != null && qrUrl['url'].startsWith('http')) {
                _showDialogBOX(context);
              }
            } else {
              print("Please login first");
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
            decoration: BoxDecoration(
                color: Color(0xFF89E469),
                border: Border.all(width: 1),
                borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                Icon(Icons.add),
                SizedBox(width: 5),
                Text(
                  "Add whatsApp",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoutSection() {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
          decoration: BoxDecoration(
              color: Color(0xFF89E469),
              border: Border.all(width: 1),
              borderRadius: BorderRadius.circular(15)),
          child: Text(
            "WhatsApp Groups",
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
          ),
        ),
        Spacer(),
        InkWell(
          onTap: () async {
            bool? res = await Whatsapp().logoutWhatsApp(user!.uid);
            if (res == true) {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Logout successfully"), backgroundColor: Colors.green));
              setState(() {
                isWhatsAppLogin.value = false;
                readSelectedGroups.clear();
                sendSelectedGroups.clear();
                readSwitchController.clearSwitches();
                sendSwitchController.clearSwitches();
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("ERROR Please try again later"), backgroundColor: Colors.red));
            }
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            decoration: BoxDecoration(
                color: Color(0xFF89E469),
                border: Border.all(width: 1),
                borderRadius: BorderRadius.circular(15)),
            child: Row(
              children: [
                Icon(Icons.logout, size: 25),
                SizedBox(width: 10),
                Text(
                  "LogOut Whatsapp",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupsSection({
    required String title,
    required bool isReadSection,
  }) {
    List<Map<String, dynamic>> selectedGroups = isReadSection ? readSelectedGroups : sendSelectedGroups;
    List<Map<String, dynamic>> searchResults = isReadSection ? readSearchResults : sendSearchResults;
    TextEditingController searchController = isReadSection ? readSearchController : sendSearchController;
    SwitchControllers switchController = isReadSection ? readSwitchController : sendSwitchController;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),

        if (isWhatsAppLogin.value) ...[
          // Search bar
          Container(
            margin: EdgeInsets.only(bottom: 20),
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.grey.shade300)),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey[600]),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: searchController,
                    onChanged: (query) => searchGroups(query, isReadSection),
                    decoration: InputDecoration(
                      hintText: "Search WhatsApp groups to add...",
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                ),
                if (searchController.text.isNotEmpty)
                  IconButton(
                    icon: Icon(Icons.clear, color: Colors.grey[600]),
                    onPressed: () {
                      searchController.clear();
                      allGroupsController.clearSearch();
                      searchGroups('', isReadSection);
                    },
                  ),
              ],
            ),
          ),

          // Search results dropdown
          if (searchResults.isNotEmpty)
            Container(
              margin: EdgeInsets.only(bottom: 20),
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Search Results:",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  SizedBox(height: 10),
                  ...searchResults.map((group) => InkWell(
                    onTap: () => addGroupToSelected(group, isReadSection),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      margin: EdgeInsets.only(bottom: 5),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.add, color: Colors.green, size: 18),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              group["name"] ?? "Unknown Group",
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )).toList(),
                ],
              ),
            ),
        ],

        // Selected groups list
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                spacing: 5,
                children: [
                  Expanded(flex: 1, child: Text("# No.", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                    flex: 4,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                      decoration: BoxDecoration(
                          color: Colors.greenAccent,
                          borderRadius: BorderRadius.circular(5)),
                      child: Text("Group Name"),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                          color: Colors.blueGrey,
                          borderRadius: BorderRadius.circular(5)),
                      child: Text("Auto-Sharing"),
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(5)),
                      child: Text("Delete"),
                    ),
                  ),
                ],
              ),
              Divider(),

              // Selected groups list
              if (!isWhatsAppLogin.value)
                _buildPlaceholderText("Please connect your WhatsApp account to manage groups.")
              else if (selectedGroups.isEmpty)
                _buildPlaceholderText("No groups added yet. Search and click on group names to add them.")
              else
                Column(
                  children: [
                    ...List.generate(selectedGroups.length, (index) {
                      final group = selectedGroups[index];
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(flex: 1, child: Text("${index + 1}.")),
                              Expanded(flex: 4, child: Text(group["name"] ?? "Unknown Group")),
                              Expanded(
                                flex: 2,
                                child: Obx(() => Switch(
                                  value: switchController.getSwitchValue(index),
                                  onChanged: (val) {
                                    switchController.setButton(index, val);
                                    setState(() {
                                      selectedGroups[index]['state'] = val;
                                      // Reset confirmation status when switch is toggled
                                      if (isReadSection) {
                                        readGroupsConfirmed = false;
                                      } else {
                                        sendGroupsConfirmed = false;
                                      }
                                    });
                                  },
                                  activeColor: Colors.green,
                                ),),
                              ),

                              Expanded(
                                flex: 1,
                                child: IconButton(
                                  onPressed: () => _showDeleteDialog(context, index, isReadSection),
                                  icon: Icon(Icons.delete, color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                          Divider(),
                        ],
                      );
                    }),
                  ],
                ),

              SizedBox(height: 20),

              if (isWhatsAppLogin.value && selectedGroups.isNotEmpty&&
                  (isReadSection ? !readGroupsConfirmed : !sendGroupsConfirmed))
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    /*ElevatedButton(
                      onPressed: () => null,//saveSelectedGroupsToServer(),
                      child: Text("Save Groups"),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white),
                    ),
                    */
                    ElevatedButton(
                      onPressed: () => getConfirmedGroups(isReadSection),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.black),
                      child:  Text("Confirm"),
                    )
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderText(String text) {
    return Padding(
      padding: EdgeInsets.all(20),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey[600],
          fontStyle: FontStyle.italic,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, int index, bool isReadSection) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete Group"),
        content: Text("Are you sure you want to remove this group?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              removeGroupFromSelected(index, isReadSection);
              Navigator.pop(context);
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}