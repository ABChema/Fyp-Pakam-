// controllers/whatsapp_group_controller.dart
import 'package:get/get.dart';

class whatsAppGroupController extends GetxController {
  // All groups (read or send)
  final List<Map<String, dynamic>> _allGroups = [];
  List<Map<String, dynamic>> get allGroups => _allGroups;

  // Filtered groups based on search
  final RxList<Map<String, dynamic>> _filteredGroups = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> get filteredGroups => _filteredGroups;

  // Search query
  final RxString _searchQuery = ''.obs;
  String get searchQuery => _searchQuery.value;

  // Initialize with groups
  void initialize(List<Map<String, dynamic>> groups) {
    _allGroups.assignAll(groups);
    _filteredGroups.assignAll(groups);
  }

  // Filter groups based on search query
  void filterGroups(String query) {
    _searchQuery.value = query;
    if (query.isEmpty) {
      _filteredGroups.assignAll(_allGroups);
    } else {
      _filteredGroups.assignAll(
        _allGroups.where((group) {
          final groupName = group["name"]?.toString().toLowerCase() ?? '';
          return groupName.contains(query.toLowerCase());
        }).toList(),
      );
    }
  }

  // Clear search
  void clearSearch() {
    _searchQuery.value = '';
    _filteredGroups.assignAll(_allGroups);
  }
}