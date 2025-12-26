import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Services/DartService/Telegram.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../Controller/SwitchControllers.dart';
import '../../Controller/TelegramController.dart';
import '../../Services/DartService/Whatsapp.dart'; // For server URL
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';
import '../../components/WebSideBar.dart';
import '../../components/customContainer.dart';

class Webtelegram extends StatefulWidget {
  const Webtelegram({super.key});

  @override
  State<Webtelegram> createState() => _WebtelegramState();
}

class _WebtelegramState extends State<Webtelegram> {
  // --- User and Login State ---
  User? user = FirebaseAuth.instance.currentUser;
  var isTelegramLogin = false.obs;
  bool communitiesFetched = false;

  // --- Bot Token and Loading State ---
  TextEditingController botController = TextEditingController();
  bool isBotTokenValid = false;
  bool isLoadingToken = false;

  // logging out bool
  bool isLoggingOut = false;

  // --- Confirmation Flags ---
  bool readGroupsConfirmed = false;
  bool sendGroupsConfirmed = false;
  bool readGroupsChanged = false;
  bool sendGroupsChanged = false;

  // --- Controllers for managing groups and switches ---
  late final telegramGroupController allGroupsController;
  late final SwitchControllers readSwitchController;
  late final SwitchControllers sendSwitchController;

  // --- Selected groups lists ---
  List<Map<String, dynamic>> readSelectedGroups = [];
  List<Map<String, dynamic>> sendSelectedGroups = [];

  // --- Search controllers and results ---
  TextEditingController readSearchController = TextEditingController();
  TextEditingController sendSearchController = TextEditingController();
  List<Map<String, dynamic>> readSearchResults = [];
  List<Map<String, dynamic>> sendSearchResults = [];

  // --- QR Code and Auth State ---
  Timer? _authStatusTimer;
  Timer? _qrGenerationTimer;
  StreamController<Map<String, dynamic>>? _qrStreamController;

  // *** SOLUTION: The "Lock" flag to prevent race conditions ***
  bool _isAuthProcessOngoing = false;

  @override
  void initState() {
    super.initState();
    initializeTelegramData();
  }

  @override
  void dispose() {
    _isAuthProcessOngoing = false; // Ensure flag is reset
    _qrStreamController?.close();
    _authStatusTimer?.cancel();
    _qrGenerationTimer?.cancel();
    super.dispose();
  }

  // --- Initialization ---
  void initializeTelegramData() async {
    // Initialize controllers immediately
    allGroupsController =
        Get.put(telegramGroupController(), tag: 'allTelegramGroups');
    readSwitchController =
        Get.put(SwitchControllers(), tag: "TelegramReadGroups");
    sendSwitchController =
        Get.put(SwitchControllers(), tag: "TelegramSendGroups");

    if (user != null) {
      // Start loading data in background - DON'T await anything here
      _loadDataInBackground();
    }
  }

  // --- Data Fetching and Saving ---

  Future<void> fetchTelegramCommunities() async {
    if (!mounted) return;
    if (botController.text.isEmpty) {
      return; // Don't show error if called automatically
    }

    setState(() => isLoadingToken = true);
    try {
      final res =
          await Telegram().getCommunities(user!.uid, botController.text);
      if (res != null && res['chats'] != null) {
        List<Map<String, dynamic>> fetchedChats =
            List<Map<String, dynamic>>.from(res['chats']
                .map((chat) => {'id': chat['id'], 'title': chat['title']}));
        allGroupsController.initialize(fetchedChats);

        if (!mounted) return;
        setState(() {
          communitiesFetched = true;
          isBotTokenValid = true;
        });

        print("Communities fetched in background!");
      }
    } catch (e) {
      print("Error fetching communities: $e");
      if (!mounted) return;
      setState(() {
        isBotTokenValid = false;
      });
    } finally {
      if (mounted) {
        setState(() => isLoadingToken = false);
      }
    }
  }

  void _loadDataInBackground() async {
    try {
      // Load groups from database first
      final response = await Telegram().getGroups(user!.uid);
      if (response != null && mounted) {
        setState(() {
          if (response['readGroups'] != null) {
            readSelectedGroups =
                List<Map<String, dynamic>>.from(response['readGroups']);
            readSwitchController.initializeSwitches(readSelectedGroups.length);
            for (int i = 0; i < readSelectedGroups.length; i++) {
              readSwitchController.setButton(
                  i, readSelectedGroups[i]['state'] ?? false);
            }
            readGroupsConfirmed = true;
            readGroupsChanged = false;
          }
          if (response['sendGroups'] != null) {
            sendSelectedGroups =
                List<Map<String, dynamic>>.from(response['sendGroups']);
            sendSwitchController.initializeSwitches(sendSelectedGroups.length);
            for (int i = 0; i < sendSelectedGroups.length; i++) {
              sendSwitchController.setButton(
                  i, sendSelectedGroups[i]['state'] ?? false);
            }
            sendGroupsConfirmed = true;
            sendGroupsChanged = false;
          }
          if (response['token'] != null && response['token'].isNotEmpty) {
            botController.text = response['token'];
            isBotTokenValid = true;
          }
        });

        //    print("✅ Groups loaded and displayed immediately!");
      }

      // Then check login status
      bool loginStatus = await Telegram().getStatus(user!.uid);
      if (mounted && loginStatus) {
        isTelegramLogin.value = loginStatus;
      }
      final res = await Telegram().getToken(user!.uid);
      if (res != null) {
        setState(() {
          isBotTokenValid = true;
          botController.text = res;
        });
      }

      // Finally, load communities in background if logged in
      if (loginStatus && botController.text.isNotEmpty && mounted) {
        _fetchCommunitiesInBackground();
      }
    } catch (e) {
      print("Error loading data: $e");
    }
  }

  void _fetchCommunitiesInBackground() async {
    try {
      final res =
          await Telegram().getCommunities(user!.uid, botController.text);
      if (res != null && res['chats'] != null && mounted) {
        List<Map<String, dynamic>> fetchedChats =
            List<Map<String, dynamic>>.from(res['chats']
                .map((chat) => {'id': chat['id'], 'title': chat['title']}));
        allGroupsController.initialize(fetchedChats);

        setState(() {
          communitiesFetched = true;
        });

          print("✅ Communities loaded in background!");
      }
    } catch (e) {
      print("Error fetching communities in background: $e");
    }
  }

  Future<void> fetchPreviouslySelectedGroups() async {
    try {
      final response = await Telegram().getGroups(user!.uid);
      if (response == null) return;

      if (!mounted) return;

      setState(() {
        if (response['readGroups'] != null) {
          readSelectedGroups =
              List<Map<String, dynamic>>.from(response['readGroups']);
          readSwitchController.initializeSwitches(readSelectedGroups.length);
          for (int i = 0; i < readSelectedGroups.length; i++) {
            readSwitchController.setButton(
                i, readSelectedGroups[i]['state'] ?? false);
          }
          readGroupsConfirmed = true;
          readGroupsChanged = false;
        }
        if (response['sendGroups'] != null) {
          sendSelectedGroups =
              List<Map<String, dynamic>>.from(response['sendGroups']);
          sendSwitchController.initializeSwitches(sendSelectedGroups.length);
          for (int i = 0; i < sendSelectedGroups.length; i++) {
            sendSwitchController.setButton(
                i, sendSelectedGroups[i]['state'] ?? false);
          }
          sendGroupsConfirmed = true;
          sendGroupsChanged = false;
        }
        if (response['token'] != null && response['token'].isNotEmpty) {
          botController.text = response['token'];
          isBotTokenValid = true;
        }
      });
    } catch (e) {
      print("Error fetching previously selected Telegram groups: $e");
    }
  }

  // In _WebtelegramState class

  Future<void> saveSelectedGroupsToServer({String? successMessage}) async { // <-- MODIFIED HERE
    try {
      List<Map<String, dynamic>> readGroupsToSave = List.generate(
        readSelectedGroups.length,
            (i) => {
          ...readSelectedGroups[i],
          'state': readSwitchController.getSwitchValue(i)
        },
      );
      List<Map<String, dynamic>> sendGroupsToSave = List.generate(
        sendSelectedGroups.length,
            (i) => {
          ...sendSelectedGroups[i],
          'state': sendSwitchController.getSwitchValue(i)
        },
      );

      final res = await Telegram()
          .storeGroups(user!.uid, readGroupsToSave, sendGroupsToSave);

      if (!mounted) return;
      if (res == true) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          // Use the provided message or a default one
          content: Text(successMessage ?? "Configuration saved successfully!"),
          backgroundColor: Colors.green,
        ));
      } else {
        throw Exception("Failed to save configuration.");
      }
    } catch (e) {
      print("Error saving groups to server: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Error saving configuration. Please try again."),
        backgroundColor: Colors.red,
      ));
      // Re-throw the exception so the calling function knows about the failure.
      throw e;
    }
  }

  // --- Group Management Logic ---

  void searchGroups(String query, bool isReadSection) {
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
        readGroupsConfirmed = false;
        readGroupsChanged = true; // Mark as changed
        if (!readSelectedGroups.any((g) => g["id"] == group["id"])) {
          readSelectedGroups.add(
              {'id': group['id'], 'title': group['title'], 'state': false});
          readSwitchController
              .updateSwitchesForGroups(readSelectedGroups.length);
        }
        print(readSelectedGroups);
        readSearchResults.clear();
        readSearchController.clear();
      } else {
        sendGroupsConfirmed = false;
        sendGroupsChanged = true; // Mark as changed
        if (!sendSelectedGroups.any((g) => g["id"] == group["id"])) {
          sendSelectedGroups.add(
              {'id': group['id'], 'title': group['title'], 'state': false});
          sendSwitchController
              .updateSwitchesForGroups(sendSelectedGroups.length);
        }
        print(sendSelectedGroups);
        sendSearchResults.clear();
        sendSearchController.clear();
      }
      allGroupsController.clearSearch();
    });
  }

// In _WebtelegramState class

// In _WebtelegramState class

// REPLACE your function with this corrected version
  Future<void> removeGroupFromSelected(int index, bool isReadSection) async {
    // --- FIX IS HERE ---
    // 1. Declare AND initialize the variable immediately by removing the item
    //    from the list *before* calling setState.
    final Map<String, dynamic> removedGroup;

    if (isReadSection) {
      removedGroup = readSelectedGroups.removeAt(index);
    } else {
      removedGroup = sendSelectedGroups.removeAt(index);
    }

    // 2. Now call setState just to update the UI with the already-changed lists.
    setState(() {
      if (isReadSection) {
        readSwitchController.removeSwitchAt(index);
      } else {
        sendSwitchController.removeSwitchAt(index);
      }
    });

    try {
      // Attempt to save the new (shorter) list to the server
      await saveSelectedGroupsToServer(successMessage: "Group deleted successfully!");

      // If the deletion was successful, we also need to confirm the changes
      // to prevent the "Confirm" button from reappearing unnecessarily.
      setState(() {
        if (isReadSection) {
          readGroupsConfirmed = true;
          readGroupsChanged = false;
        } else {
          sendGroupsConfirmed = true;
          sendGroupsChanged = false;
        }
      });
    } catch (e) {
      // If the server save failed, restore the group to the list
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Failed to delete group. Please try again."),
        backgroundColor: Colors.red,
      ));
      // The variable 'removedGroup' is now guaranteed to have a value here.
      setState(() {
        if (isReadSection) {
          readSelectedGroups.insert(index, removedGroup);
          readSwitchController.updateSwitchesForGroups(readSelectedGroups.length);
        } else {
          sendSelectedGroups.insert(index, removedGroup);
          sendSwitchController.updateSwitchesForGroups(sendSelectedGroups.length);
        }
      });
    }
  }
  void getConfirmedGroups(bool isReadSection) {
    saveSelectedGroupsToServer();
    setState(() {
      if (isReadSection) {
        print("read Groups:$readSelectedGroups");
        readGroupsConfirmed = true;
        readGroupsChanged = false; // Reset change flag
      } else {
        print("Send Groups:$sendSelectedGroups");
        sendGroupsConfirmed = true;
        sendGroupsChanged = false; // Reset change flag
      }
    });
  }

  // --- QR/Auth Methods ---
  void _showDialogBOX(BuildContext context) {
    if (_isAuthProcessOngoing) return; // Prevent opening multiple dialogs
    _isAuthProcessOngoing = true; // Set the lock

    _qrStreamController = StreamController<Map<String, dynamic>>();
    _generateQrcode();
    _startQrGenerationTimer();

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text("Scan QR Code from your Mobile"),
            content: StreamBuilder<Map<String, dynamic>>(
              stream: _qrStreamController!.stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting ||
                    !snapshot.hasData) {
                  return const Center(
                      child: Text("Please wait, generating QR code...",
                          style: TextStyle(color: Colors.green)));
                }
                if (snapshot.hasError) {
                  return Center(
                      child: Text("Error: ${snapshot.error}",
                          style: TextStyle(color: Colors.red)));
                }
                final data = snapshot.data!;
                if (data['type'] == 'qr_code' && data['imageBytes'] != null) {
                  return Center(
                      child: Container(
                          width: 400,
                          height: 400,
                          decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8)),
                          child: Image.memory(data['imageBytes'],
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                      child: Text("Failed to load QR Code")))));
                }
                return const Center(
                    child: Text("Waiting for authentication..."));
              },
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    _isAuthProcessOngoing = false; // Release the lock
                    _qrStreamController?.close();
                    _authStatusTimer?.cancel();
                    _qrGenerationTimer?.cancel();
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text("Cancel")),
            ],
          );
        }).then((_) {
      _isAuthProcessOngoing =
          false; // Release the lock when dialog is dismissed
      _qrStreamController?.close();
      _authStatusTimer?.cancel();
      _qrGenerationTimer?.cancel();
    });
  }

  void _startQrGenerationTimer() {
    _qrGenerationTimer?.cancel();
    _qrGenerationTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      // Check lock before refreshing QR
      if (_isAuthProcessOngoing) {
        _generateQrcode();
      } else {
        timer.cancel();
      }
    });
  }

  void _generateQrcode() async {
    // Check lock
    if (!_isAuthProcessOngoing) return;

    try {
      final response = await http.get(
          Uri.parse('${Whatsapp.server}/telegram/setup?userId=${user!.uid}'));
      if (response.statusCode == 200) {
        if (!_qrStreamController!.isClosed && _isAuthProcessOngoing)
          _qrStreamController!
              .add({'type': 'qr_code', 'imageBytes': response.bodyBytes});
        if ((_authStatusTimer == null || !_authStatusTimer!.isActive) &&
            _isAuthProcessOngoing) _pollForAuthStatus();
      } else {
        if (!_qrStreamController!.isClosed && _isAuthProcessOngoing)
          _qrStreamController!.addError(
              'Failed to generate QR. Status: ${response.statusCode}');
      }
    } catch (e) {
      if (!_qrStreamController!.isClosed && _isAuthProcessOngoing)
        _qrStreamController!.addError('Network error: $e');
    }
  }

  void _pollForAuthStatus() {
    // Check lock
    if (!_isAuthProcessOngoing) return;

    _authStatusTimer?.cancel();
    _authStatusTimer = Timer.periodic(Duration(seconds: 1), (timer) async {
      // Check mounted state AND the lock flag inside the timer
      if (!mounted || !_isAuthProcessOngoing) {
        timer.cancel();
        return;
      }

      try {
        final response = await http.get(Uri.parse(
            '${Whatsapp.server}/telegram/status?userId=${user!.uid}'));

        if (!mounted || !_isAuthProcessOngoing) return;

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['status'] == 'success') {
            // **** CRITICAL FIX: Set the lock to false IMMEDIATELY ****
            _isAuthProcessOngoing = false;

            // Now cancel timers
            timer.cancel();
            _qrGenerationTimer?.cancel();

            // Now do UI work safely
            if (Navigator.canPop(context)) Navigator.of(context).pop();

            isTelegramLogin.value = true;

            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text("Login Successful!"),
                backgroundColor: Colors.green));

            // **NEW: Automatically get token and fetch communities after successful login**
            await _handlePostLoginSetup();
          }
        }
      } catch (e) {
        print('Polling error: $e');
      }
    });
  }

  Future<void> _handlePostLoginSetup() async {
    try {
      // Get the token from server after successful login
      final tokenResponse = await Telegram().getToken(user!.uid);
      if (tokenResponse != null && tokenResponse.isNotEmpty) {
        setState(() {
          botController.text = tokenResponse;
          isBotTokenValid = true; // Mark token as valid
          isLoadingToken = false; // Ensure loading state is false
        });

        // Automatically fetch communities
        await fetchTelegramCommunities();

        // Fetch previously selected groups
        await fetchPreviouslySelectedGroups();

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Bot token set and communities loaded automatically!"),
          backgroundColor: Colors.green,
        ));
      } else {
        // If no token found, show message to user
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Please enter your bot token to continue."),
          backgroundColor: Colors.orange,
        ));
      }
    } catch (e) {
      print("Error in post-login setup: $e");
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            "Login successful, but failed to load bot token. Please enter it manually."),
        backgroundColor: Colors.orange,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            DesktopandWebappbarwidget(),
            SizedBox(height: 20),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                      flex: 2,
                      child: Container(
                          height: MediaQuery.of(context).size.height * 0.85,
                          padding: EdgeInsets.only(left: 5, right: 5, top: 10),
                          margin: EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(width: 1)),
                          child: SingleChildScrollView(child: Websidebar()))),
                  SizedBox(width: 20),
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
                            Row(children: [
                              Obx(() => customContainer(
                                  color: Color(0xFFB7D3DF),
                                  text: "Total Telegram Channels",
                                  count:
                                      "${allGroupsController.allGroups.length}",
                                  imagePath: "assets/images/telegramIcon.png",
                                  isDesktop: true,
                                  height:
                                      MediaQuery.of(context).size.height * 0.25,
                                  width:
                                      MediaQuery.of(context).size.width * 0.15))
                            ]),
                            SizedBox(height: 50),

                            // Login/Logout and Bot Token Section
                            Obx(() {
                              if (!isTelegramLogin.value) {
                                return _buildLoginButton();
                              } else {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLogoutSection(),
                                    SizedBox(height: 20),
                                    _buildBotTokenSection(),
                                  ],
                                );
                              }
                            }),
                            SizedBox(height: 20),

                            // Read and Send Group sections are now always visible
                            _buildGroupsSection(
                                title: "Channels/Groups to Read Messages From",
                                isReadSection: true),
                            SizedBox(height: 40),
                            _buildGroupsSection(
                                title: "Channels/Groups to Send Messages To",
                                isReadSection: false),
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

  // --- Widget Builder Methods ---

  Widget _buildLoginButton() {
    return Row(
      children: [
        InkWell(
            onTap: () => _showDialogBOX(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
              decoration: BoxDecoration(
                  color: Color(0xFF9DD6EE),
                  border: Border.all(width: 1),
                  borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                  Icon(Icons.add),
                  SizedBox(width: 5),
                  Text(
                    "Add Telegram",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildLogoutSection() {
    return Row(
      children: [
        Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            decoration: BoxDecoration(
                color: Color(0xFF9DD6EE),
                border: Border.all(width: 1),
                borderRadius: BorderRadius.circular(15)),
            child: Text("Telegram Channels",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500))),
        Spacer(),
        InkWell(
          onTap: isLoggingOut
              ? null
              : () async {
                  if (!mounted) return;

                  setState(() {
                    isLoggingOut = true;
                  });

                  bool res = await Telegram().logOutTelegram(user!.uid);
                  if (!mounted) return;

                  setState(() {
                    isLoggingOut = false;
                  });

                  if (res) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text("Logout Successfully"),
                        backgroundColor: Colors.green));
                    isTelegramLogin.value = false;
                    setState(() {
                      communitiesFetched = false;
                      isBotTokenValid = false;
                      botController.clear();
                      readSelectedGroups.clear();
                      sendSelectedGroups.clear();
                      readSwitchController.clearSwitches();
                      sendSwitchController.clearSwitches();
                      allGroupsController.clearSearch();
                    });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text("Logout failed"),
                        backgroundColor: Colors.red));
                  }
                },
          child: Container(
              padding: EdgeInsets.symmetric(horizontal: 50, vertical: 15),
              decoration: BoxDecoration(
                  color:
                      isLoggingOut ? Colors.grey.shade400 : Color(0xFF9DD6EE),
                  border: Border.all(width: 1),
                  borderRadius: BorderRadius.circular(15)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.logout,
                    size: 25,
                    color: isLoggingOut ? Colors.grey.shade600 : Colors.black),
                SizedBox(width: 10),
                Text(isLoggingOut ? "Logging out..." : "LogOut Telegram",
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: isLoggingOut
                            ? Colors.grey.shade600
                            : Colors.black)),
                if (isLoggingOut) ...[
                  SizedBox(width: 10),
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.grey.shade600),
                    ),
                  ),
                ]
              ])),
        ),
      ],
    );
  }
// Add this new function to your _WebtelegramState class
  void _showUpdateTokenDialog() {
    final TextEditingController updateController = TextEditingController();
    bool isDialogLoading = false;

    showDialog(
      context: context,
      barrierDismissible: false, // Prevent closing while loading
      builder: (context) {
        // Use a StatefulBuilder to manage the dialog's own state (for the loading indicator)
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            title: Text("Update Token"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: updateController,
                  //obscureText: true,
                  decoration: InputDecoration(
                      hintText: "Enter new token",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      )),
                ),
                if (isDialogLoading) ...[
                  SizedBox(height: 15),
                  CircularProgressIndicator(),
                  SizedBox(height: 5),
                  Text("Validating and saving...")
                ]
              ],
            ),
            actions: [
              TextButton(
                  onPressed: isDialogLoading ? null : () => Navigator.of(context).pop(),
                  child: Text("Cancel")),
              ElevatedButton(
                  onPressed: isDialogLoading
                      ? null
                      : () async {
                    if (updateController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Please enter a new token"),
                          backgroundColor: Colors.red));
                      return;
                    }

                    // --- ATOMIC OPERATION STARTS HERE ---
                    setDialogState(() {
                      isDialogLoading = true;
                    });

                    try {
                      // We call getCommunities because it has the side-effect of saving the token.
                      // This validates the token and saves it in a single server call.
                      final res = await Telegram().getCommunities(
                          user!.uid, updateController.text);

                      // Check if the token was valid (server returned communities)
                      if (res != null && res['chats'] != null) {
                        // If successful, update the main screen's state
                        setState(() {
                          botController.text = updateController.text;
                          List<Map<String, dynamic>> fetchedChats =
                          List<Map<String, dynamic>>.from(res['chats'].map(
                                  (chat) => {
                                'id': chat['id'],
                                'title': chat['title']
                              }));
                          allGroupsController.initialize(fetchedChats);
                          communitiesFetched = true;
                        });

                        Navigator.of(context).pop(); // Close the dialog
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text("Token updated successfully!"),
                          backgroundColor: Colors.green,
                        ));
                      } else {
                        // The token was invalid
                        throw Exception("Invalid token or no communities found.");
                      }
                    } catch (e) {
                      // Show error inside the dialog
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text("Failed to update token: ${e.toString()}"),
                        backgroundColor: Colors.red,
                      ));
                    } finally {
                      // Always stop loading indicator
                      setDialogState(() {
                        isDialogLoading = false;
                      });
                    }
                  },
                  child: Text("Update"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[300],
                  )),
            ],
          );
        });
      },
    );
  }
  Widget _buildBotTokenSection() {
    return Row(
      children: <Widget>[
        SizedBox(
            width: 300,
            child: TextField(
                controller: botController,
                //obscureText: true, // Good practice to hide the token
                enabled: !isBotTokenValid, // Disabled when token is valid
                decoration: InputDecoration(
                  hintText:
                  isBotTokenValid ? "Bot token loaded" : "Enter bot token",
                  border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: isBotTokenValid,
                  fillColor: isBotTokenValid ? Colors.grey.shade100 : null,
                ))),
        SizedBox(width: 30),
        // Only show fetch button if token is not valid
        if (!isBotTokenValid)
          ElevatedButton(
            onPressed: isLoadingToken ? null : fetchTelegramCommunities,
            style: ElevatedButton.styleFrom(
                backgroundColor:
                isLoadingToken ? Colors.grey.shade400 : Color(0xFF9DD6EE),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: isLoadingToken
                ? Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.black))),
              SizedBox(width: 8),
              Text("Fetching...")
            ])
                : Text("Fetch Communities"),
          )
        // Show a status indicator and update button when token is valid
        else
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle, color: Colors.green, size: 20),
                    SizedBox(width: 8),
                    Text(
                      "Token Active",
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 20,
              ),
              InkWell(
                onTap: () {
                  _showUpdateTokenDialog(); // We'll create this new function
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.blue.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.update, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "Update Token",
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
  Widget _buildGroupsSection(
      {required String title, required bool isReadSection}) {
    List<Map<String, dynamic>> selectedGroups =
        isReadSection ? readSelectedGroups : sendSelectedGroups;
    List<Map<String, dynamic>> searchResults =
        isReadSection ? readSearchResults : sendSearchResults;
    TextEditingController searchController =
        isReadSection ? readSearchController : sendSearchController;
    SwitchControllers switchController =
        isReadSection ? readSwitchController : sendSwitchController;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 10),

        // Search bar and results are now conditional
        if (isTelegramLogin.value && communitiesFetched) ...[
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
                        onChanged: (query) =>
                            searchGroups(query, isReadSection),
                        decoration: InputDecoration(
                            hintText: "Search channels to add...",
                            border: InputBorder.none,
                            hintStyle: TextStyle(color: Colors.grey[600])))),
                if (searchController.text.isNotEmpty)
                  IconButton(
                      icon: Icon(Icons.clear, color: Colors.grey[600]),
                      onPressed: () {
                        searchController.clear();
                        allGroupsController.clearSearch();
                        searchGroups('', isReadSection);
                      }),
              ],
            ),
          ),
          if (searchResults.isNotEmpty && searchController.text.isNotEmpty)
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
                        offset: Offset(0, 2))
                  ]),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Search Results:",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  SizedBox(height: 10),
                  ...searchResults.map((group) => InkWell(
                      onTap: () => addGroupToSelected(group, isReadSection),
                      child: Container(
                          padding:
                              EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          margin: EdgeInsets.only(bottom: 5),
                          decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color: Colors.grey.shade200)),
                          child: Row(children: [
                            Icon(Icons.add, color: Colors.green, size: 18),
                            SizedBox(width: 10),
                            Expanded(
                                child: Text(group["title"] ?? "Unknown Group",
                                    style: TextStyle(fontSize: 14)))
                          ])))),
                ],
              ),
            ),
        ],
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                spacing: 5,
                children: [
                  Expanded(
                      flex: 1,
                      child: Text("# No.",
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(
                      flex: 4,
                      child: Container(
                          padding:
                              EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                          decoration: BoxDecoration(
                              color: Colors.lightBlue,
                              borderRadius: BorderRadius.circular(5)),
                          child: Text("Channel Name"))),
                  Expanded(
                      flex: 2,
                      child: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                              color: Colors.blueGrey,
                              borderRadius: BorderRadius.circular(5)),
                          child: Text("Auto-Sharing"))),
                  Expanded(
                      flex: 1,
                      child: Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(5)),
                          child: Text("Delete"))),
                ],
              ),
              Divider(),

              // The content inside the table is now fully conditional
              if (!isTelegramLogin.value)
                _buildPlaceholderText(
                    "Please connect your Telegram account to manage channels.")
              else if (selectedGroups.isEmpty)
                _buildPlaceholderText(
                    "No channels added yet. Search and click to add them.")
              else
                ...List.generate(selectedGroups.length, (index) {
                  final group = selectedGroups[index];
                  return Column(children: [
                    Row(children: [
                      Expanded(flex: 1, child: Text("${index + 1}.")),
                      Expanded(
                          flex: 4,
                          child: Text(group["title"] ?? "Unknown Channel")),
                      Expanded(
                          flex: 2,
                          child: Obx(() => Switch(
                              value: switchController.getSwitchValue(index),
                              onChanged: (val) {
                                switchController.setButton(index, val);
                                setState(() {
                                  selectedGroups[index]['state'] = val;
                                  if (isReadSection) {
                                    readGroupsConfirmed = false;
                                    readGroupsChanged = true; // Mark as changed
                                  } else {
                                    sendGroupsConfirmed = false;
                                    sendGroupsChanged = true; // Mark as changed
                                  }
                                });
                              },
                              activeColor: Colors.blue))),
                      Expanded(
                          flex: 1,
                          child: IconButton(
                              onPressed: () => _showDeleteDialog(
                                  context, index, isReadSection),
                              icon: Icon(Icons.delete, color: Colors.red)))
                    ]),
                    Divider()
                  ]);
                }),
              SizedBox(height: 20),
              if (selectedGroups.isNotEmpty &&
                  selectedGroups.isNotEmpty &&
                  (isReadSection ? !readGroupsConfirmed : !sendGroupsConfirmed))
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  ElevatedButton(
                      onPressed: () => getConfirmedGroups(isReadSection),
                      child: Text("Confirm "),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white))
                ]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderText(String text) {
    return Padding(
        padding: EdgeInsets.all(20),
        child: Text(text,
            style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic),
            textAlign: TextAlign.center));
  }

// In _WebtelegramState class

// REPLACE the old dialog function with this one
  void _showDeleteDialog(BuildContext context, int index, bool isReadSection) {
    bool isDeleting = false; // State for the loading indicator

    showDialog(
        context: context,
        barrierDismissible: false, // Don't allow closing while deleting
        builder: (dialogContext) {
          // StatefulBuilder allows the dialog to rebuild independently of the main screen
          return StatefulBuilder(
              builder: (context, setDialogState) {
                return AlertDialog(
                    title: Text("Delete Channel/Group"),
                    content: Text("Are you sure you want to remove this item? This action will be saved immediately."),
                    actions: [
                      TextButton(
                        // Disable the cancel button while deleting
                          onPressed: isDeleting ? null : () => Navigator.pop(dialogContext),
                          child: Text("Cancel")),
                      // This is our new, improved Delete button
                      ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              // Grey out the button when deleting
                              disabledBackgroundColor: Colors.red.withOpacity(0.5)
                          ),
                          onPressed: isDeleting ? null : () async {
                            // Show loading indicator
                            setDialogState(() {
                              isDeleting = true;
                            });

                            // Call the async delete function
                            await removeGroupFromSelected(index, isReadSection);

                            // This code runs only after the above await is complete
                            if (mounted) {
                              Navigator.pop(dialogContext);
                            }
                          },
                          child: isDeleting
                              ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                              : Text("Delete")
                      )
                    ]);
              }
          );
        });
  }
}
