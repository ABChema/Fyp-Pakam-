import 'package:get/get.dart';

class telegramGroupController extends GetxController {
  // All available channels/groups - NOW OBSERVABLE
  final RxList<Map<String, dynamic>> _allGroups = <Map<String, dynamic>>[].obs;
  // The getter can now directly return the observable list
  RxList<Map<String, dynamic>> get allGroups => _allGroups;

  // Filtered channels/groups based on search
  final RxList<Map<String, dynamic>> _filteredGroups = <Map<String, dynamic>>[].obs;
  List<Map<String, dynamic>> get filteredGroups => _filteredGroups;

  // Search query
  final RxString _searchQuery = ''.obs;
  String get searchQuery => _searchQuery.value;

  // Initialize with channels/groups
  void initialize(List<Map<String, dynamic>> groups) {
    _allGroups.assignAll(groups);
    _filteredGroups.assignAll(groups);
    // You can also add update() here if you have listeners that need a manual push,
    // but with RxList, it's usually not necessary.
  }

  // Filter groups based on search query (using 'title' for Telegram)
  void filterGroups(String query) {
    _searchQuery.value = query;
    if (query.isEmpty) {
      _filteredGroups.assignAll(_allGroups);
    } else {
      _filteredGroups.assignAll(
        _allGroups.where((group) {
          final groupName = group["title"]?.toString().toLowerCase() ?? '';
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