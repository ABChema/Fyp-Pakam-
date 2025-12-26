import 'package:get/get.dart';

class SwitchControllers extends GetxController {
  RxList<bool> isCheckedList = <bool>[].obs;

  // Initialize switches for a specific number of groups
  void initializeSwitches(int groupCount, {bool defaultValue = false}) {
    isCheckedList.clear();
    isCheckedList.addAll(List.generate(groupCount, (index) => defaultValue));
  }

  // Safely add a switch if it doesn't exist at the index
  void ensureSwitchExists(int index, {bool defaultValue = false}) {
    while (isCheckedList.length <= index) {
      isCheckedList.add(defaultValue);
    }
  }

  // Set switch value at specific index
  void setButton(int index, bool value) {
    ensureSwitchExists(index);
    if (index < isCheckedList.length) {
      isCheckedList[index] = value;
    }
  }

  // Get switch value at specific index
  bool getSwitchValue(int index) {
    ensureSwitchExists(index);
    return index < isCheckedList.length ? isCheckedList[index] : false;
  }

  // Add a switch with specific value
  void addSwitch(bool initialValue) {
    isCheckedList.add(initialValue);
  }

  // Remove switch at specific index
  void removeSwitchAt(int index) {
    if (index >= 0 && index < isCheckedList.length) {
      isCheckedList.removeAt(index);
    }
  }

  // Update switches when groups change
  void updateSwitchesForGroups(int newGroupCount) {
    if (newGroupCount > isCheckedList.length) {
      // Add new switches for new groups
      int switchesToAdd = newGroupCount - isCheckedList.length;
      for (int i = 0; i < switchesToAdd; i++) {
        isCheckedList.add(false);
      }
    } else if (newGroupCount < isCheckedList.length) {
      // Remove excess switches
      isCheckedList.removeRange(newGroupCount, isCheckedList.length);
    }
  }

  // Clear all switches
  void clearSwitches() {
    isCheckedList.clear();
  }
}