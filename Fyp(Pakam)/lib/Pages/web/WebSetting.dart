import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/WebSideBar.dart';
import 'package:get/get.dart';

import '../../Controller/SwitchController.dart';
import '../../components/DekstopSidebar.dart';
import '../../components/DesktopAppBarIntroWidget.dart';
import '../../components/DesktopAppbarWidget.dart';



class Websetting extends StatefulWidget {
  const Websetting({super.key});

  @override
  State<Websetting> createState() => _WebsettingState();
}
// DATA MODEL FOR A BRAND
class Brand {
  final String id;
  String name;
  String code;

  Brand({required this.id, required this.name, required this.code});
}

// ENUM FOR BITLEY STATE MANAGEMENT
enum BitleyState { noToken, display, editing }
class _WebsettingState extends State<Websetting> {

  bool _isLoading = true; // For initial data load
  bool _isSaving = false; // For showing progress on save buttons

  // --- TEXTEDITING CONTROLLERS ---
  final TextEditingController _headerController = TextEditingController();
  final TextEditingController _footerController = TextEditingController();
  final TextEditingController _bitleyTokenController = TextEditingController();

  // --- GETX CONTROLLERS AND OBSERVABLES ---
  final SwitchController whatsAppSwitchController =
      Get.put(SwitchController(), tag: "WhatsApp status");
  final SwitchController telegramSwitchController =
      Get.put(SwitchController(), tag: "Telegram status");
  final _bitleyState = BitleyState.noToken.obs; // State for Bitley input

  // --- UI AND DATA LISTS ---
  List<String> settingOptions = [
    "Affiliate Codes",
    "WhatsApp and Telegram Settings",
    "Telegram bot Settings",
    "Bitley code Setting"
  ];
  List<bool> isExpandedList = [];
  final List<Brand> _brands = [];

  final String _userId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    isExpandedList = List.generate(settingOptions.length, (index) => false);
    _loadSettings();
  }

  @override
  void dispose() {
    _headerController.dispose();
    _footerController.dispose();
    _bitleyTokenController.dispose();
    super.dispose();
  }

  // --- DATA FETCHING AND UPDATING LOGIC ---

  /// Fetches settings from the server and populates the UI.
  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    final settings = await Dartservercotrollers().getSettings(_userId);
    if (settings != null && mounted) {
      // Populate WhatsApp/Telegram settings
      final status = settings['status'] as Map<String, dynamic>? ?? {};
      whatsAppSwitchController.setButton(status['Whatsapp'] ?? false);
      telegramSwitchController.setButton(status['Telegram'] ?? false);
      _headerController.text = settings['header'] ?? '';
      _footerController.text = settings['footer'] ?? '';

      // Populate Bitley settings state
      final bitleyToken = settings['bitley'] as String?;
      if (bitleyToken != null && bitleyToken.isNotEmpty) {
        _bitleyTokenController.text = bitleyToken;
        _bitleyState.value = BitleyState.display;
      } else {
        _bitleyState.value = BitleyState.noToken;
      }

      // Populate Brands
      final brandsData = settings['Brands'] as List<dynamic>? ?? [];
      _brands.clear();
      for (var brandMap in brandsData) {
        final map = brandMap as Map<String, dynamic>;
        if (map.keys.isNotEmpty) {
          final name = map.keys.first;
          final code = map.values.first as String;
          _brands.add(Brand(
            id: DateTime.now().millisecondsSinceEpoch.toString() + name,
            name: name,
            code: code,
          ));
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Failed to load settings. Please try again later."),
          backgroundColor: Colors.red,
        ));
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  /// Helper function to update the brands list on the server.
  Future<void> _updateBrandsInBackend() async {
    // Format the local list into the required JSON structure
    List<Map<String, String>> brandsPayload =
        _brands.map((b) => {b.name: b.code}).toList();

    bool? success = await Dartservercotrollers().updateSetiings(
      _userId,
      {'Brands': brandsPayload},
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success == true
            ? "Brands updated successfully!"
            : "Failed to update brands."),
        backgroundColor: success == true ? Colors.green : Colors.red,
      ));
    }
  }

  // --- DIALOGS FOR BRAND MANAGEMENT ---

  Future<void> _showBrandDialog({Brand? existingBrand}) async {
    final _brandNameController =
        TextEditingController(text: existingBrand?.name ?? '');
    final _brandCodeController =
        TextEditingController(text: existingBrand?.code ?? '');
    final isUpdating = existingBrand != null;

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(isUpdating ? 'Update Brand' : 'Add New Brand'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                TextField(
                  controller: _brandNameController,
                  decoration: InputDecoration(
                      labelText: 'Brand Name', border: OutlineInputBorder()),
                ),
                SizedBox(height: 16),
                TextField(
                  controller: _brandCodeController,
                  decoration: InputDecoration(
                      labelText: 'Brand Code', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: Text(isUpdating ? 'Update' : 'Add'),
              onPressed: () {
                final name = _brandNameController.text.toLowerCase();
                final code = _brandCodeController.text;

                if (name.isNotEmpty && code.isNotEmpty) {
                  setState(() {
                    if (isUpdating) {
                      existingBrand.name = name;
                      existingBrand.code = code;
                    } else {
                      _brands.add(Brand(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          name: name,
                          code: code));
                    }
                  });
                  _updateBrandsInBackend();
                  Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showDeleteConfirmationDialog(Brand brand) async {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: Text(
              'Are you sure you want to delete the brand "${brand.name}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Delete'),
              onPressed: () {
                setState(() {
                  _brands.removeWhere((b) => b.id == brand.id);
                });
                _updateBrandsInBackend();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // --- UI HELPER WIDGETS ---

  Widget buildRow(
      int index, String number, String setting, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        color: Colors.transparent,
        child: Row(
          children: [
            Text(number),
            SizedBox(width: 10),
            Expanded(
              child:
                  Text(setting, style: TextStyle(fontWeight: FontWeight.w500)),
            ),
            Icon(isExpandedList[index]
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
          color: Colors.blueGrey[50], borderRadius: BorderRadius.circular(8.0)),
      child: Row(children: [
        Expanded(
            flex: 3,
            child: Text("Brand Name",
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.blueGrey[800]))),
        Expanded(
            flex: 3,
            child: Text("Brand Code",
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.blueGrey[800]))),
        Expanded(
            flex: 2,
            child: Text("Actions",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.blueGrey[800]))),
      ]),
    );
  }

  Widget _buildAffiliateCodes() {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: _brands.length,
      itemBuilder: (context, index) {
        final brand = _brands[index];
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(children: [
              Expanded(flex: 3, child: Text(brand.name)),
              Expanded(flex: 3, child: Text(brand.code)),
              Expanded(
                flex: 2,
                child:
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  IconButton(
                      onPressed: () => _showBrandDialog(existingBrand: brand),
                      icon: Icon(Icons.edit_outlined,
                          size: 22, color: Colors.blueAccent),
                      tooltip: 'Update Brand'),
                  IconButton(
                      onPressed: () => _showDeleteConfirmationDialog(brand),
                      icon: Icon(Icons.delete_outline,
                          size: 22, color: Colors.redAccent),
                      tooltip: 'Delete Brand'),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _buildWhatsAppTelegramSettings() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildSettingSwitch("Enable WhatsApp Auto-sharing", Colors.green,
          whatsAppSwitchController),
      _buildSettingSwitch("Enable Telegram Auto-sharing", Colors.blue.shade500,
          telegramSwitchController),
      Divider(thickness: 2),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        child: Text("Enter Message Header",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
                fontSize: 16)),
      ),
      _buildInputField(minlines: 3, controller: _headerController),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        child: Text("Enter Message Footer",
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey[800],
                fontSize: 16)),
      ),
      _buildInputField(minlines: 3, controller: _footerController),
    ]);
  }

  Widget _buildTelegramBotSettings() {
    return Column(children: [Text("Telegram Bot Settings coming soon...")]);
  }

  Widget _buildInputField(
      {String label = '',
      String hint = '',
      int minlines = 1,
      required TextEditingController controller,
      bool enabled = true}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: TextField(
        controller: controller,
        enabled: enabled,
        minLines: minlines,
        maxLines: 5,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: !enabled,
          fillColor: Colors.grey[200],
        ),
      ),
    );
  }

  Widget _buildSettingSwitch(
      String title, Color color, SwitchController controller) {
    return ListTile(
        title: Text(title),
        trailing: Obx(() => Switch(
            value: controller.getSwitchValue(),
            activeColor: color,
            onChanged: (val) => controller.setButton(val))));
  }

  Widget _buildBitleyCodeSettings() {
    return Obx(() {
      final bool isTextFieldEnabled = _bitleyState.value != BitleyState.display;
      return Row(children: [
        Expanded(
            flex: 8,
            child: _buildInputField(
                label: "Bitly Token",
                hint: "Enter your token",
                controller: _bitleyTokenController,
                enabled: isTextFieldEnabled)),
        Expanded(flex: 2, child: _buildBitleyActionButtons()),
      ]);
    });
  }

  Widget _buildBitleyActionButtons() {
    switch (_bitleyState.value) {
      case BitleyState.noToken:
        return SizedBox(
            height: 45,
            child: _customButton("Add Code", () async {
              if (_bitleyTokenController.text.isEmpty) return;
              bool? res = await Dartservercotrollers().updateSetiings(
                  _userId, {"bitley": _bitleyTokenController.text});
              if (res == true) {
                _bitleyState.value = BitleyState.display;
              }
            }));
      case BitleyState.display:
        return Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          IconButton(
              onPressed: () => _bitleyState.value = BitleyState.editing,
              icon:
                  Icon(Icons.edit_outlined, size: 22, color: Colors.blueAccent),
              tooltip: 'Edit Token'),
          IconButton(
              onPressed: () async {
                bool? res = await Dartservercotrollers()
                    .updateSetiings(_userId, {"bitley": ""});
                if (res == true) {
                  _bitleyTokenController.clear();
                  _bitleyState.value = BitleyState.noToken;
                }
              },
              icon:
                  Icon(Icons.delete_outline, size: 22, color: Colors.redAccent),
              tooltip: 'Delete Token'),
        ]);
      case BitleyState.editing:
        return Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          IconButton(
              onPressed: () => _bitleyState.value = BitleyState.display,
              icon: Icon(Icons.cancel_outlined, color: Colors.redAccent),
              tooltip: 'Cancel Edit'),
          IconButton(
              onPressed: () async {
                if (_bitleyTokenController.text.isEmpty) return;
                bool? res = await Dartservercotrollers().updateSetiings(
                    _userId, {"bitley": _bitleyTokenController.text});
                if (res == true) {
                  _bitleyState.value = BitleyState.display;
                }
              },
              icon: Icon(Icons.save_as_outlined, color: Colors.green),
              tooltip: 'Save Changes'),
        ]);
    }
  }

  // --- MAIN BUILD METHOD ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DesktopandWebappbarwidget(),
            SizedBox(height: 20),
            Expanded(
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.85,
                    padding: EdgeInsets.only(left: 5, right: 5, top: 10),
                    margin: EdgeInsets.only(bottom: 5),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(width: 1, color: Colors.grey.shade300)),
                    child: SingleChildScrollView(child: Websidebar()),
                  ),
                ),
                SizedBox(width: 20),
                Expanded(
                  flex: 8,
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.85,
                    padding: EdgeInsets.all(10),
                    margin: EdgeInsets.only(bottom: 5),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border:
                            Border.all(width: 1, color: Colors.grey.shade300)),
                    child: _isLoading
                        ? Center(child: CircularProgressIndicator())
                        : SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DesktopandWebappbarintrowidget(),
                                SizedBox(height: 20),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey.shade300),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10),
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          color: Color(0xFFF5F5F5),
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          child: Text("# No",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                        Expanded(
                                          flex: 6,
                                          child: Container(
                                            margin: EdgeInsets.symmetric(
                                                horizontal: 10),
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Color(0xFFE8F5E9),
                                              borderRadius:
                                              BorderRadius.circular(6),
                                            ),
                                            child: Text("Setting Options",
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.green[800])),
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 6),
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey[100],
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text("Expand",
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold)),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: 20,),
                                Container(
                                  decoration: BoxDecoration(
                                      border: Border.all(
                                          color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(4)),
                                  child: Column(
                                    children: List.generate(
                                        settingOptions.length, (index) {
                                      return Column(
                                        children: [
                                          buildRow(
                                              index,
                                              "${index + 1}.",
                                              settingOptions[index],
                                              () => setState(() =>
                                                  isExpandedList[index] =
                                                      !isExpandedList[index])),
                                          if (index < settingOptions.length - 1)
                                            Divider(
                                                thickness: 1.0, height: 1.0),
                                          if (isExpandedList[index])
                                            Container(
                                              color: Colors.grey[50],
                                              width: double.infinity,
                                              child: Padding(
                                                  padding: const EdgeInsets.all(
                                                      16.0),
                                                  child: _buildExpandedContent(
                                                      index)),
                                            ),
                                          if (isExpandedList[index])
                                            Divider(
                                                thickness: 1.0, height: 1.0),
                                        ],
                                      );
                                    }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _customButton(String label, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
      child: Text(label, style: TextStyle(color: Colors.white, fontSize: 16)),
    );
  }

  Widget _buildExpandedContent(int index) {
    switch (index) {
      case 0:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildTableHeader(),
          SizedBox(height: 10),
          _buildAffiliateCodes(),
          SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            SizedBox(
                height: 45,
                width: 200,
                child: _customButton("Add Brand", () => _showBrandDialog()))
          ])
        ]);
      case 1:
        return Column(children: [
          _buildWhatsAppTelegramSettings(),
          SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            SizedBox(
                height: 45,
                width: 200,
                child: ElevatedButton(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: _isSaving
                        ? null
                        : () async {
                            setState(() => _isSaving = true);
                            Map<String, dynamic> data = {
                              "status": {
                                "Whatsapp":
                                    whatsAppSwitchController.getSwitchValue(),
                                "Telegram":
                                    telegramSwitchController.getSwitchValue()
                              },
                              "header": _headerController.text,
                              "footer": _footerController.text,
                            };
                            final res = await Dartservercotrollers()
                                .updateSetiings(_userId, data);
                            if (mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(
                                content: Text(res == true
                                    ? "Settings Updated"
                                    : "Update Failed"),
                                backgroundColor:
                                    res == true ? Colors.green : Colors.red,
                              ));
                              setState(() => _isSaving = false);
                            }
                          },
                    child: _isSaving
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2))
                        : Text("Confirm Setting",
                            style: TextStyle(color: Colors.white)))),
          ])
        ]);
      case 2:
        return _buildTelegramBotSettings();
      case 3:
        return _buildBitleyCodeSettings();
      default:
        return Container();
    }
  }
}
