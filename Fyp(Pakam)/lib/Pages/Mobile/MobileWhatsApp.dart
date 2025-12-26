import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../Controller/SwitchControllers.dart';
import '../../Controller/whatsAppController.dart';
import '../../Services/DartService/Whatsapp.dart';
import '../../components/CustomDrawerMobile.dart';
import '../../components/customContainer.dart';
import '../../components/mobileAppBarWidget.dart';
import '../../components/mobileAppbarIntroWidget.dart';

class Mobilewhatsapp extends StatefulWidget {
  const Mobilewhatsapp({super.key});

  @override
  State<Mobilewhatsapp> createState() => _MobilewhatsappState();
}

class _MobilewhatsappState extends State<Mobilewhatsapp> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  User? user = FirebaseAuth.instance.currentUser;

  // --- LOGIC MIRRORS Webwhatsapp.dart ---

  bool readGroupsConfirmed = false;
  bool sendGroupsConfirmed = false;
  late final whatsAppGroupController allGroupsController;
  late final SwitchControllers readSwitchController;
  late final SwitchControllers sendSwitchController;

  List<Map<String, dynamic>> readSelectedGroups = [];
  List<Map<String, dynamic>> sendSelectedGroups = [];

  TextEditingController readSearchController = TextEditingController();
  TextEditingController sendSearchController = TextEditingController();

  List<Map<String, dynamic>> readSearchResults = [];
  List<Map<String, dynamic>> sendSearchResults = [];

  var isWhatsAppLogin = false.obs;
  var groupLength = 0.obs;

  @override
  void initState() {
    super.initState();
    initializeWhatsAppData();
  }

  Future<void> initializeWhatsAppData() async {
    allGroupsController =
        Get.put(whatsAppGroupController(), tag: 'allGroups_mobile');
    readSwitchController =
        Get.put(SwitchControllers(), tag: "WhatsAPPReadGroups_mobile");
    sendSwitchController =
        Get.put(SwitchControllers(), tag: "WhatsAPPSendGroups_mobile");

    if (user == null) return;

    isWhatsAppLogin.value =
        await Whatsapp().checkWhatsAppLogin(user!.uid) ?? false;
    if (isWhatsAppLogin.value) {
      fetchgroups();
      await fetchPreviouslySelectedGroups();
    }

    if (mounted) setState(() {});
  }

  void fetchgroups() async {
    if (user == null) return;
    try {
      final groups = await Whatsapp().getWhatsappgroup(user!.uid);
      if (mounted) {
        groupLength.value = groups.length;
        allGroupsController.initialize(groups);
        setState(() {});
      }
    } catch (e) {
      print("Error fetching groups: $e");
      if (mounted) groupLength.value = 0;
      if (mounted) setState(() {});
    }
  }

  Future<void> fetchPreviouslySelectedGroups() async {
    if (user == null) return;
    try {
      final response = await Whatsapp().getGroups(user!.uid);

      if (mounted) {
        setState(() {
          if (response != null && response['readGroups'] != null) {
            readSelectedGroups =
                List<Map<String, dynamic>>.from(response['readGroups']);
            readSwitchController.initializeSwitches(readSelectedGroups.length);
            for (int i = 0; i < readSelectedGroups.length; i++) {
              readSwitchController.setButton(
                  i, readSelectedGroups[i]['state'] ?? false);
            }
          }
          readGroupsConfirmed = true;

          if (response != null && response['sendGroups'] != null) {
            sendSelectedGroups =
                List<Map<String, dynamic>>.from(response['sendGroups']);
            sendSwitchController.initializeSwitches(sendSelectedGroups.length);
            for (int i = 0; i < sendSelectedGroups.length; i++) {
              sendSwitchController.setButton(
                  i, sendSelectedGroups[i]['state'] ?? false);
            }
          }
          sendGroupsConfirmed = true;
        });
      }
    } catch (e) {
      print("Error fetching previously selected groups: $e");
    }
  }

  // ---- PORTED FROM DESKTOP ---
  Future<void> saveSelectedGroupsToServer({String? successMessage}) async {
    if (user == null) return;
    try {
      List<Map<String, dynamic>> readGroupsToSave = List.generate(
          readSelectedGroups.length,
          (i) => {
                ...readSelectedGroups[i],
                'state': readSwitchController.getSwitchValue(i)
              });
      List<Map<String, dynamic>> sendGroupsToSave = List.generate(
          sendSelectedGroups.length,
          (i) => {
                ...sendSelectedGroups[i],
                'state': sendSwitchController.getSwitchValue(i)
              });

      final res = await Whatsapp()
          .storeGroups(user!.uid, readGroupsToSave, sendGroupsToSave);

      if (!mounted) return;
      if (res!=null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content:
                Text(successMessage ?? "Configuration saved successfully!"),
            backgroundColor: Colors.green));
      } else {
        throw Exception("Failed to save groups to server");
      }
    } catch (e) {
      print("Error saving groups to server: $e");
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Error saving groups. Please try again."),
            backgroundColor: Colors.red));
      throw e;
    }
  }

  void searchGroups(String query, bool isReadSection) {
    allGroupsController.filterGroups(query);
    setState(() => isReadSection
        ? readSearchResults = List.from(allGroupsController.filteredGroups)
        : sendSearchResults = List.from(allGroupsController.filteredGroups));
  }

  void addGroupToSelected(Map<String, dynamic> group, bool isReadSection) {
    setState(() {
      if (isReadSection) {
        if (!readSelectedGroups.any((g) => g["id"] == group["id"])) {
          readSelectedGroups.add({...group, 'state': false});
          readSwitchController
              .updateSwitchesForGroups(readSelectedGroups.length);
          readGroupsConfirmed = false;
        }
        readSearchController.clear();
        readSearchResults.clear();
      } else {
        if (!sendSelectedGroups.any((g) => g["id"] == group["id"])) {
          sendSelectedGroups.add({...group, 'state': false});
          sendSwitchController
              .updateSwitchesForGroups(sendSelectedGroups.length);
          sendGroupsConfirmed = false;
        }
        sendSearchController.clear();
        sendSearchResults.clear();
      }
      allGroupsController.clearSearch();
    });
  }

  // ---- PORTED FROM DESKTOP ---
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
        if (isReadSection)
          readGroupsConfirmed = true;
        else
          sendGroupsConfirmed = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Failed to delete group. Restoring..."),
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
    saveSelectedGroupsToServer(successMessage: "Changes confirmed and saved!");
    setState(() {
      if (isReadSection) {
        readGroupsConfirmed = true;
      } else {
        sendGroupsConfirmed = true;
      }
    });
  }

  // ---- BUILD WIDGETS ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: const customDrawerMobile(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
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
                    color: const Color(0xFFB1EEBC),
                    text: "Total WhatsApp Group",
                    count: "${groupLength.value}",
                    imagePath: "assets/images/whatsappIcon.png")),
                const SizedBox(height: 30),
                _buildGroupsSection(
                    title: "Groups to Read Messages From",
                    isReadSection: true),
                const SizedBox(height: 30),
                _buildGroupsSection(
                    title: "Groups to Send Messages To",
                    isReadSection: false),
                const SizedBox(height: 30),
              ],
            ),
          ),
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

    if (!isWhatsAppLogin.value) {
      return Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Center(
              child: Text(
                  'Please log in to WhatsApp on the web/desktop version to manage your groups here.',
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
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold))),
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
              color: Colors.grey[200], borderRadius: BorderRadius.circular(25)),
          child: TextField(
              controller: searchController,
              onChanged: (query) => searchGroups(query, isReadSection),
              decoration: const InputDecoration(
                  hintText: "Search and add groups...",
                  border: InputBorder.none,
                  icon: Icon(Icons.search))),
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
                  title: Text(group["name"] ?? "Unknown Group"),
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
                Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                        "No groups added yet. Use the search bar to find and add groups.",
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                            fontStyle: FontStyle.italic),
                        textAlign: TextAlign.center))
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
                      child: Row(
                        children: [
                          Expanded(flex: 1, child: Text("${index + 1}.")),
                          Expanded(
                              flex: 4,
                              child: Text(group["name"] ?? "Unknown Group",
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
                                            switchController.setButton(
                                                index, val);
                                            setState(() => isReadSection
                                                ? readGroupsConfirmed = false
                                                : sendGroupsConfirmed = false);
                                          },
                                          activeColor: Colors.green))))),
                          Expanded(
                              flex: 2,
                              child: Center(
                                  child: IconButton(
                                      onPressed: () => _showDeleteDialog(
                                          context, index, isReadSection),
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red)))),
                        ],
                      ),
                    );
                  },
                ),
              ],
              if (selectedGroups.isNotEmpty && !isConfirmed)
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                        onPressed: () => getConfirmedGroups(isReadSection),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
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

  Widget _buildHeaderRow() {
    final headerStyle = Theme.of(context)
        .textTheme
        .titleSmall
        ?.copyWith(fontWeight: FontWeight.bold);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text("#", style: headerStyle)),
          Expanded(flex: 4, child: Text("Group Name", style: headerStyle)),
          Expanded(
              flex: 3,
              child: Center(child: Text("Sharing", style: headerStyle))),
          Expanded(
              flex: 2,
              child: Center(child: Text("Delete", style: headerStyle))),
        ],
      ),
    );
  }

  // ---- PORTED FROM DESKTOP ---
  void _showDeleteDialog(BuildContext context, int index, bool isReadSection) {
    bool isDeleting = false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Delete Group"),
              content: const Text(
                  "Are you sure? This will immediately remove the group and save the changes."),
              actions: [
                TextButton(
                  onPressed:
                      isDeleting ? null : () => Navigator.pop(dialogContext),
                  child: const Text("Cancel"),
                ),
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
                ),
              ],
            );
          },
        );
      },
    );
  }
}
