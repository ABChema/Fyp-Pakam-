import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:fyppakam/components/CustomDrawerMobile.dart';
import 'package:fyppakam/components/mobileAppBarWidget.dart';
import 'package:fyppakam/components/mobileAppbarIntroWidget.dart';
import 'package:get/get.dart';

import '../../Controller/SwitchController.dart';

// DATA MODEL AND ENUM (No changes needed)
class Brand {
  final String id;
  String name;
  String code;

  Brand({required this.id, required this.name, required this.code});
}

enum BitleyState { noToken, display, editing }

class settingMobile extends StatefulWidget {
  const settingMobile({super.key});

  @override
  State<settingMobile> createState() => _settingMobileState();
}

class _settingMobileState extends State<settingMobile> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  // --- STATE MANAGEMENT (No changes needed) ---
  bool _isLoading = true;
  bool _isSaving = false;

  final TextEditingController _headerController = TextEditingController();
  final TextEditingController _footerController = TextEditingController();
  final TextEditingController _bitleyTokenController = TextEditingController();

  final SwitchController whatsAppSwitchController =
  Get.put(SwitchController(), tag: "WhatsApp status");
  final SwitchController telegramSwitchController =
  Get.put(SwitchController(), tag: "Telegram status");
  final _bitleyState = BitleyState.noToken.obs;

  final List<bool> _isPanelExpanded = [true, false, false, false]; // Expanded the first panel by default

  final List<Brand> _brands = [];
  late final String _userId; // Made late final

  @override
  void initState() {
    super.initState();
    // Ensure user is not null before using the UID
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _userId = user.uid;
      _loadSettings();
    } else {
      // Handle case where user is not logged in
      setState(() => _isLoading = false);
      // Optionally, navigate away or show an error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Error: User not authenticated."),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  @override
  void dispose() {
    _headerController.dispose();
    _footerController.dispose();
    _bitleyTokenController.dispose();
    super.dispose();
  }

  // --- DATA & LOGIC (No changes needed) ---

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final settings = await Dartservercotrollers().getSettings(_userId);
    if (settings != null && mounted) {
      final status = settings['status'] as Map<String, dynamic>? ?? {};
      whatsAppSwitchController.setButton(status['Whatsapp'] ?? false);
      telegramSwitchController.setButton(status['Telegram'] ?? false);
      _headerController.text = settings['header'] ?? '';
      _footerController.text = settings['footer'] ?? '';

      final bitleyToken = settings['bitley'] as String?;
      if (bitleyToken != null && bitleyToken.isNotEmpty) {
        _bitleyTokenController.text = bitleyToken;
        _bitleyState.value = BitleyState.display;
      } else {
        _bitleyState.value = BitleyState.noToken;
      }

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
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text("Failed to load settings."),
        backgroundColor: Colors.red,
      ));
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _updateBrandsInBackend() async {
    List<Map<String, String>> brandsPayload =
    _brands.map((b) => {b.name: b.code}).toList();
    bool? success = await Dartservercotrollers()
        .updateSetiings(_userId, {'Brands': brandsPayload});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(success == true
            ? "Brands updated successfully!"
            : "Failed to update brands."),
        backgroundColor: success == true ? Colors.green : Colors.red,
      ));
    }
  }

  // DIALOGS (No changes needed)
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(isUpdating ? 'Update Brand' : 'Add New Brand'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            _buildInputField(label: 'Brand Name', controller: _brandNameController),
            const SizedBox(height: 16),
            _buildInputField(label: 'Brand Code', controller: _brandCodeController),
          ]),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: _buttonStyle(),
              child: Text(isUpdating ? 'Update' : 'Add'),
              onPressed: () {
                final name = _brandNameController.text;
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Confirm Deletion'),
          content: Text(
              'Are you sure you want to delete the brand "${brand.name}"?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Delete'),
              onPressed: () {
                setState(() => _brands.removeWhere((b) => b.id == brand.id));
                _updateBrandsInBackend();
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  // --- NEW: A consistent button style ---
  ButtonStyle _buttonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.green[700],
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    );
  }


  // --- UI BUILD METHOD (Updated) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: customDrawerMobile(),
      backgroundColor: Colors.grey[100], // A light background color for contrast
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Container to give the app bar a background color
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                children: [
                  Mobileappbarwidget(),
                  const SizedBox(height: 5),
                  Mobileappbarintrowidget(scaffoldKey: scaffoldKey),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            if (_isLoading)
              const Center(
                  child: Padding(
                    padding: EdgeInsets.all(50.0),
                    child: CircularProgressIndicator(),
                  ))
            else
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: _buildSettingsList(), // The main settings UI
              ),
          ],
        ),
      ),
    );
  }

  // --- MOBILE UI HELPER WIDGETS ---

  /// Builds the main list of settings using our new styled ExpansionPanels
  Widget _buildSettingsList() {
    return ExpansionPanelList(
      elevation: 0, // We will use our own decoration for shadow/border
      dividerColor: Colors.transparent,
      materialGapSize: 12.0, // Spacing between panels
      expansionCallback: (int index, bool isExpanded) {
        setState(() {
          _isPanelExpanded[index] = isExpanded;
        });
      },
      children: [
        _buildAffiliatePanel(),
        _buildSocialSharingPanel(),
        _buildTelegramBotPanel(),
        _buildBitleyPanel(),
      ],
    );
  }

  // --- NEW: A reusable method to create our beautifully styled panels ---
  ExpansionPanel _buildStyledExpansionPanel({
    required String title,
    required String leadingText,
    required Widget body,
    required bool isExpanded,
  }) {
    const radius = Radius.circular(12.0);

    return ExpansionPanel(
      backgroundColor: Colors.transparent,
      canTapOnHeader: true,
      isExpanded: isExpanded,
      headerBuilder: (context, isExpanded) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: radius,
              // If expanded, bottom corners are sharp to connect to the body
              bottom: isExpanded ? Radius.zero : radius,
            ),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.green[100],
              foregroundColor: Colors.green[800],
              child: Text(leadingText, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
          ),
        );
      },
      body: Container(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(bottom: radius),
          // Add border to sides and bottom, but not top, to merge with header
          border: Border(
            left: BorderSide(color: Colors.grey.shade300),
            right: BorderSide(color: Colors.grey.shade300),
            bottom: BorderSide(color: Colors.grey.shade300),
          ),
        ),
        child: body,
      ),
    );
  }

  // --- UI BUILDERS FOR EXPANSION PANELS (Now using the helper) ---

  ExpansionPanel _buildAffiliatePanel() {
    return _buildStyledExpansionPanel(
      leadingText: '1',
      title: 'Affiliate Codes',
      isExpanded: _isPanelExpanded[0],
      body: Column(
        children: [
          _brands.isEmpty
              ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 24.0),
            child: Text("No brands added yet. Click 'Add Brand' to start."),
          )
              : ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _brands.length,
            itemBuilder: (context, index) {
              final brand = _brands[index];
              return Card(

                elevation: 0,
                color: Colors.grey[50],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                margin: const EdgeInsets.only(bottom: 8,top: 8),

                child: ListTile(
                  title: Text(brand.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Code: ${brand.code}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(onPressed: () => _showBrandDialog(existingBrand: brand), icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent)),
                      IconButton(onPressed: () => _showDeleteConfirmationDialog(brand), icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: () => _showBrandDialog(),
              icon: const Icon(Icons.add),
              label: const Text("Add Brand"),
              style: _buttonStyle(),
            ),
          ),
        ],
      ),
    );
  }

  ExpansionPanel _buildSocialSharingPanel() {
    return _buildStyledExpansionPanel(
      leadingText: '2',
      title: 'Social Auto-Sharing',
      isExpanded: _isPanelExpanded[1],
      body: Column(
        children: [
          _buildSettingSwitch("Enable WhatsApp Auto-sharing", Colors.green, whatsAppSwitchController),
          _buildSettingSwitch("Enable Telegram Auto-sharing", Colors.blue, telegramSwitchController),
          const Divider(height: 30),
          _buildInputField(label: "Message Header", controller: _headerController, minlines: 3),
          const SizedBox(height: 16),
          _buildInputField(label: "Message Footer", controller: _footerController, minlines: 3),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: _isSaving ? null : () async {
                setState(() => _isSaving = true);
                Map<String, dynamic> data = {
                  "status": {"Whatsapp": whatsAppSwitchController.getSwitchValue(), "Telegram": telegramSwitchController.getSwitchValue()},
                  "header": _headerController.text, "footer": _footerController.text,
                };
                final res = await Dartservercotrollers().updateSetiings(_userId, data);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(res == true ? "Settings Updated" : "Update Failed"),
                    backgroundColor: res == true ? Colors.green : Colors.red,
                  ));
                  setState(() => _isSaving = false);
                }
              },
              style: _buttonStyle(),
              child: _isSaving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text("Confirm Settings"),
            ),
          )
        ],
      ),
    );
  }

  ExpansionPanel _buildTelegramBotPanel() {
    return _buildStyledExpansionPanel(
      leadingText: '3',
      title: 'Telegram Bot Settings',
      isExpanded: _isPanelExpanded[2],
      body: const Padding(
        padding: EdgeInsets.symmetric(vertical: 24.0),
        child: Text("Telegram Bot Settings coming soon...", style: TextStyle(color: Colors.grey)),
      ),
    );
  }

  ExpansionPanel _buildBitleyPanel() {
    return _buildStyledExpansionPanel(
      leadingText: '4',
      title: 'Bitly Integration',
      isExpanded: _isPanelExpanded[3],
      body: Obx(() {
        final bool isTextFieldEnabled = _bitleyState.value != BitleyState.display;
        return Column(
          children: [
            _buildInputField(label: "Bitly Token", controller: _bitleyTokenController, enabled: isTextFieldEnabled),
            const SizedBox(height: 16),
            _buildBitleyActionButtons(),
          ],
        );
      }),
    );
  }

  // --- GENERIC UI WIDGET BUILDERS (Updated for consistency) ---

  Widget _buildSettingSwitch(String title, Color color, SwitchController controller) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      trailing: Obx(() => Switch(
        value: controller.getSwitchValue(),
        activeColor: color,
        onChanged: (val) => controller.setButton(val),
      )),
    );
  }

  Widget _buildInputField(
      {required String label,
        required TextEditingController controller,
        int minlines = 1,
        bool enabled = true}) {
    return TextField(
      controller: controller,
      enabled: enabled,
      minLines: minlines,
      maxLines: 5,
      decoration: InputDecoration(
        labelText: label,
        // NEW: Consistent rounded border
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: !enabled,
        fillColor: Colors.grey[200],
      ),
    );
  }

  Widget _buildBitleyActionButtons() {
    switch (_bitleyState.value) {
      case BitleyState.noToken:
        return Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton(
            style: _buttonStyle(),
            child: const Text("Save Token"),
            onPressed: () async {
              if (_bitleyTokenController.text.isEmpty) return;
              bool? res = await Dartservercotrollers().updateSetiings(
                  _userId, {"bitley": _bitleyTokenController.text});
              if (res == true) _bitleyState.value = BitleyState.display;
            },
          ),
        );
      case BitleyState.display:
        return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          const Text("Token is saved.", style: TextStyle(color: Colors.black54)),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
            tooltip: 'Edit Token',
            onPressed: () => _bitleyState.value = BitleyState.editing,
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            tooltip: 'Delete Token',
            onPressed: () async {
              bool? res = await Dartservercotrollers()
                  .updateSetiings(_userId, {"bitley": ""});
              if (res == true) {
                _bitleyTokenController.clear();
                _bitleyState.value = BitleyState.noToken;
              }
            },
          ),
        ]);
      case BitleyState.editing:
        return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          TextButton(
            child: const Text("Cancel"),
            onPressed: () {
              _loadSettings(); // Reload settings to revert changes
              _bitleyState.value = BitleyState.display;
            },
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: _buttonStyle(),
            child: const Text("Save"),
            onPressed: () async {
              if (_bitleyTokenController.text.isEmpty) return;
              bool? res = await Dartservercotrollers().updateSetiings(
                  _userId, {"bitley": _bitleyTokenController.text});
              if (res == true) _bitleyState.value = BitleyState.display;
            },
          ),
        ]);
    }
  }
}