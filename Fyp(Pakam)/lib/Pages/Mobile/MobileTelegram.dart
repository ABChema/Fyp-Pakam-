import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Services/DartService/Telegram.dart';
import 'package:get/get.dart';

import '../../Controller/SwitchControllers.dart';
import '../../Controller/TelegramController.dart';
import '../../components/CustomDrawerMobile.dart';
import '../../components/customContainer.dart';
import '../../components/mobileAppBarWidget.dart';
import '../../components/mobileAppbarIntroWidget.dart';

class Mobiletelegram extends StatefulWidget {
  const Mobiletelegram({super.key});

  @override
  State<Mobiletelegram> createState() => _MobiletelegramState();
}

class _MobiletelegramState extends State<Mobiletelegram> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  User? user = FirebaseAuth.instance.currentUser;

  // --- State Variables (Mirrors Desktop Version) ---
  var isTelegramLogin = false.obs;
  bool communitiesFetched = false;

  TextEditingController botController = TextEditingController();
  bool isBotTokenValid = false;
  bool isLoadingToken = false;

  bool readGroupsConfirmed = false;
  bool sendGroupsConfirmed = false;
  bool readGroupsChanged = false;
  bool sendGroupsChanged = false;

  late final telegramGroupController allGroupsController;
  late final SwitchControllers readSwitchController;
  late final SwitchControllers sendSwitchController;

  List<Map<String, dynamic>> readSelectedGroups = [];
  List<Map<String, dynamic>> sendSelectedGroups = [];

  TextEditingController readSearchController = TextEditingController();
  TextEditingController sendSearchController = TextEditingController();
  List<Map<String, dynamic>> readSearchResults = [];
  List<Map<String, dynamic>> sendSearchResults = [];

  @override
  void initState() {
    super.initState();
    initializeTelegramData();
  }

  // --- LOGIC PORTED FROM DESKTOP FOR CONSISTENCY ---

  Future<void> initializeTelegramData() async {
    // Initialize controllers with unique mobile tags
    allGroupsController =
        Get.put(telegramGroupController(), tag: 'allTelegramGroups_mobile');
    readSwitchController =
        Get.put(SwitchControllers(), tag: "TelegramReadGroups_mobile");
    sendSwitchController =
        Get.put(SwitchControllers(), tag: "TelegramSendGroups_mobile");

    if (user != null) {
      await _loadDataInBackground();
    }
  }

  Future<void> _loadDataInBackground() async {
    if (user == null) return;
    try {
      // 1. Check login status first. Mobile is a companion, so it depends on web/desktop login.
      bool loginStatus = await Telegram().getStatus(user!.uid);
      if (!mounted) return;
      isTelegramLogin.value = loginStatus;
      if (!loginStatus) {
        setState(() {}); // Rebuild to show the "Please log in on web" message
        return;
      }

      // 2. Load groups and initial token from the database for a fast UI update.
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
          }
          if (response['token'] != null && response['token'].isNotEmpty) {
            botController.text = response['token'];
            isBotTokenValid = true;
          }
        });
      }

      // 3. Explicitly get the latest token to ensure it's up-to-date
      final token = await Telegram().getToken(user!.uid);
      if (token != null && mounted) {
        setState(() {
          isBotTokenValid = true;
          botController.text = token;
        });
      }

      // 4. If a valid token exists, fetch communities.
      if (loginStatus && botController.text.isNotEmpty && mounted) {
        await fetchTelegramCommunities(isAutoFetch: true);
      }
    } catch (e) {
      print("Error loading mobile telegram data: $e");
    }
  }

  Future<void> fetchTelegramCommunities({bool isAutoFetch = false}) async {
    if (botController.text.isEmpty) {
      if (!isAutoFetch && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Please enter a bot token first."),
          backgroundColor: Colors.red,
        ));
      }
      return;
    }

    if (mounted) setState(() => isLoadingToken = true);
    try {
      final res =
          await Telegram().getCommunities(user!.uid, botController.text);
      if (res != null && res['chats'] != null) {
        List<Map<String, dynamic>> fetchedChats =
            List<Map<String, dynamic>>.from(res['chats']
                .map((chat) => {'id': chat['id'], 'title': chat['title']}));
        allGroupsController.initialize(fetchedChats);

        if (mounted) {
          setState(() {
            communitiesFetched = true;
            isBotTokenValid = true;
          });
          if (!isAutoFetch) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text("Communities loaded successfully!"),
              backgroundColor: Colors.green,
            ));
          }
        }
      } else {
        if (mounted) setState(() => isBotTokenValid = false);
        if (!isAutoFetch) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text("Invalid token or no communities found."),
            backgroundColor: Colors.red,
          ));
        }
      }
    } catch (e) {
      print("Error fetching communities: $e");
    } finally {
      if (mounted) setState(() => isLoadingToken = false);
    }
  }

  Future<void> saveSelectedGroupsToServer({String? successMessage}) async {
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
          content: Text(successMessage ?? "Configuration saved successfully!"),
          backgroundColor: Colors.green,
        ));
      } else {
        throw Exception("Failed to save configuration.");
      }
    } catch (e) {
      print("Error saving groups to server: $e");
      if (!mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Error saving configuration. Please try again."),
          backgroundColor: Colors.red,
        ));
      }
      throw e;
    }
  }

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
        if (!readSelectedGroups.any((g) => g["id"] == group["id"])) {
          readSelectedGroups.add(
              {'id': group['id'], 'title': group['title'], 'state': false});
          readSwitchController
              .updateSwitchesForGroups(readSelectedGroups.length);
          readGroupsConfirmed = false;
        }
        readSearchResults.clear();
        readSearchController.clear();
      } else {
        if (!sendSelectedGroups.any((g) => g["id"] == group["id"])) {
          sendSelectedGroups.add(
              {'id': group['id'], 'title': group['title'], 'state': false});
          sendSwitchController
              .updateSwitchesForGroups(sendSelectedGroups.length);
          sendGroupsConfirmed = false;
        }
        sendSearchResults.clear();
        sendSearchController.clear();
      }
      allGroupsController.clearSearch();
    });
  }

  Future<void> removeGroupFromSelected(int index, bool isReadSection) async {
    final Map<String, dynamic> removedGroup;
    if (isReadSection) {
      removedGroup = readSelectedGroups.removeAt(index);
    } else {
      removedGroup = sendSelectedGroups.removeAt(index);
    }

    setState(() {
      if (isReadSection) {
        readSwitchController.removeSwitchAt(index);
      } else {
        sendSwitchController.removeSwitchAt(index);
      }
    });

    try {
      await saveSelectedGroupsToServer(
          successMessage: "Group deleted successfully!");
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Failed to delete group. Please try again."),
          backgroundColor: Colors.red));
      setState(() {
        if (isReadSection) {
          readSelectedGroups.insert(index, removedGroup);
          readSwitchController
              .updateSwitchesForGroups(readSelectedGroups.length);
        } else {
          sendSelectedGroups.insert(index, removedGroup);
          sendSwitchController
              .updateSwitchesForGroups(sendSelectedGroups.length);
        }
      });
    }
  }

  void getConfirmedGroups(bool isReadSection) {
    saveSelectedGroupsToServer();
    setState(() {
      if (isReadSection) {
        readGroupsConfirmed = true;
        readGroupsChanged = false;
      } else {
        sendGroupsConfirmed = true;
        sendGroupsChanged = false;
      }
    });
  }

  // --- BUILD METHODS ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: const customDrawerMobile(),
      body: RefreshIndicator(
        onRefresh: () async {
          // Add a pull-to-refresh functionality
          await initializeTelegramData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            margin: const EdgeInsets.all(8),
            child: Column(
              children: [
                Mobileappbarwidget(),
                const SizedBox(height: 5),
                Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
                SizedBox(height: MediaQuery.of(context).size.height * 0.05),

                Obx(() => customContainer(
                      color: const Color(0xFFB7D3DF),
                      text: "Total Telegram Channels",
                      count: "${allGroupsController.allGroups.length}",
                      imagePath: "assets/images/telegramIcon.png",
                    )),
                const SizedBox(height: 30),

                // Main Content Area
                _buildBotTokenSection(),
                const SizedBox(height: 30),

                _buildGroupsSection(
                    title: "Channels to Read Messages From",
                    isReadSection: true),
                const SizedBox(height: 30),
                _buildGroupsSection(
                    title: "Channels to Send Messages To",
                    isReadSection: false),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBotTokenSection() {
    if (!isTelegramLogin.value) return const SizedBox.shrink();

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Bot Token Management",
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: botController,
              enabled: !isBotTokenValid,
              //obscureText: true,
              decoration: InputDecoration(
                hintText:
                    isBotTokenValid ? "Bot token loaded" : "Enter bot token",
                border: const OutlineInputBorder(),
                filled: isBotTokenValid,
                fillColor: isBotTokenValid ? Colors.grey.shade200 : null,
              ),
            ),
            const SizedBox(height: 16),
            if (!isBotTokenValid)
              ElevatedButton.icon(
                onPressed:
                    isLoadingToken ? null : () => fetchTelegramCommunities(),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12)),
                icon: isLoadingToken
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.sync),
                label:
                    Text(isLoadingToken ? "Fetching..." : "Fetch Communities"),
              )
            else
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(8)),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle,
                              color: Colors.green.shade700),
                          const SizedBox(width: 8),
                          Text("Token Active",
                              style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold)),
                        ]),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                      onPressed: _showUpdateTokenDialog,
                      icon: const Icon(Icons.update),
                      label: const Text("Update Token"))
                ],
              ),
          ],
        ),
      ),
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
    bool isConfirmed =
        isReadSection ? readGroupsConfirmed : sendGroupsConfirmed;

    if (!isTelegramLogin.value) {
      return Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Center(
              child: Text(
                  'Please log in to your Telegram account on the web/desktop version first to manage channels here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600))),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(title,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        if (communitiesFetched)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(25)),
            child: TextField(
              controller: searchController,
              onChanged: (query) => searchGroups(query, isReadSection),
              decoration: const InputDecoration(
                  hintText: "Search and add channels...",
                  border: InputBorder.none,
                  icon: Icon(Icons.search)),
            ),
          ),
        if (searchResults.isNotEmpty && searchController.text.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: searchResults.length,
            itemBuilder: (context, index) {
              final group = searchResults[index];
              return ListTile(
                  leading: const Icon(Icons.add, color: Colors.green),
                  title: Text(group["title"] ?? "Unknown Channel"),
                  onTap: () => addGroupToSelected(group, isReadSection));
            },
          ),
        Container(
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300)),
          child: Column(
            children: [
              if (selectedGroups.isEmpty)
                _buildPlaceholderText(!communitiesFetched
                    ? "Enter your bot token and fetch communities."
                    : "No channels added yet. Use the search bar.")
              else ...[
                _buildHeaderRow(),
                const Divider(height: 1),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: selectedGroups.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final group = selectedGroups[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 4.0),
                      child: Row(children: [
                        Expanded(flex: 1, child: Text("${index + 1}.")),
                        Expanded(
                            flex: 4,
                            child: Text(group["title"] ?? "Unknown",
                                overflow: TextOverflow.ellipsis)),
                        Expanded(
                            flex: 3,
                            child: Center(
                              child: Obx(() => Transform.scale(
                                  scale: 0.8,
                                  child: Switch(

                                      value: switchController
                                          .getSwitchValue(index),
                                      onChanged: (val) {
                                        switchController.setButton(index, val);
                                        setState(() => isReadSection
                                            ? readGroupsConfirmed = false
                                            : sendGroupsConfirmed = false);
                                      }
                                      ,
                                  activeColor: Colors.blue,),

                              )),
                            )),
                        Expanded(
                            flex: 2,
                            child: Center(
                                child: IconButton(
                                    onPressed: () => _showDeleteDialog(
                                        context, index, isReadSection),
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red)))),
                      ]),
                    );
                  },
                ),
              ],
              if (selectedGroups.isNotEmpty && !isConfirmed)
                Padding(
                    padding: const EdgeInsets.only(top: 10.0, right: 16.0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child:  ElevatedButton(
                        onPressed: () => getConfirmedGroups(isReadSection),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white),
                        child: const Text("Confirm ")),
                  )
                )
            ],
          ),
        ),
      ],
    );
  }

  // --- HELPER WIDGETS AND DIALOGS ---

  Widget _buildHeaderRow() {
    final headerStyle = Theme.of(context)
        .textTheme
        .titleSmall
        ?.copyWith(fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: Row(children: [
        Expanded(flex: 1, child: Text("#", style: headerStyle)),
        Expanded(flex: 4, child: Text("Channel", style: headerStyle)),
        Expanded(
            flex: 3, child: Center(child: Text("Sharing", style: headerStyle))),
        Expanded(
            flex: 2, child: Center(child: Text("Delete", style: headerStyle))),
      ]),
    );
  }

  Widget _buildPlaceholderText(String text) {
    return Padding(
        padding: const EdgeInsets.all(20),
        child: Text(text,
            style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic),
            textAlign: TextAlign.center));
  }

  void _showUpdateTokenDialog() {
    final TextEditingController updateController = TextEditingController();
    bool isDialogLoading = false;
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return StatefulBuilder(builder: (context, setDialogState) {
            return AlertDialog(
                title: Text("Update Token"),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: updateController,
                    //  obscureText: true,
                      decoration: InputDecoration(
                          hintText: "Enter new token",
                          border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(10))))),
                  if (isDialogLoading) ...[
                    const SizedBox(height: 15),
                    const CircularProgressIndicator(),
                    const SizedBox(height: 5),
                    const Text("Validating and saving...")
                  ]
                ]),
                actions: [
                  TextButton(
                      onPressed: isDialogLoading
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text("Cancel")),
                  ElevatedButton(
                      onPressed: isDialogLoading
                          ? null
                          : () async {
                              if (updateController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text("Please enter a new token"),
                                        backgroundColor: Colors.red));
                                return;
                              }
                              setDialogState(() => isDialogLoading = true);
                              try {
                                final res = await Telegram().getCommunities(
                                    user!.uid, updateController.text);
                                if (res != null && res['chats'] != null) {
                                  setState(() {
                                    botController.text = updateController.text;
                                    List<Map<String, dynamic>> fetchedChats =
                                        List<Map<String, dynamic>>.from(
                                            res['chats'].map((chat) => {
                                                  'id': chat['id'],
                                                  'title': chat['title']
                                                }));
                                    allGroupsController
                                        .initialize(fetchedChats);
                                    communitiesFetched = true;
                                  });
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content: Text(
                                              "Token updated successfully!"),
                                          backgroundColor: Colors.green));
                                } else {
                                  throw Exception(
                                      "Invalid token or no communities found.");
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text(
                                        "Failed to update token: ${e.toString()}"),
                                    backgroundColor: Colors.red));
                              } finally {
                                setDialogState(() => isDialogLoading = false);
                              }
                            },
                      child: Text("Update"),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue[300])),
                ]);
          });
        });
  }

  void _showDeleteDialog(BuildContext context, int index, bool isReadSection) {
    bool isDeleting = false;
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(builder: (context, setDialogState) {
            return AlertDialog(
                title: Text("Delete Channel/Group"),
                content: Text(
                    "Are you sure you want to remove this item? This action will be saved immediately."),
                actions: [
                  TextButton(
                      onPressed: isDeleting
                          ? null
                          : () => Navigator.pop(dialogContext),
                      child: Text("Cancel")),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.red.withOpacity(0.5)),
                    onPressed: isDeleting
                        ? null
                        : () async {
                            setDialogState(() => isDeleting = true);
                            await removeGroupFromSelected(index, isReadSection);
                            if (mounted) Navigator.pop(dialogContext);
                          },
                    child: isDeleting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white))
                        : const Text("Delete"),
                  )
                ]);
          });
        });
  }
}
