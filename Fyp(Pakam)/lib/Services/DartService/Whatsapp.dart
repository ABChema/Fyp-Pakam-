import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
class Whatsapp {
  static const String server = "http://192.168.124.48:8080"; // Fixed double slash

  Future<Map<String, dynamic>> getQrCode(String userId) async {
    try {
      final response = await http.post(
        Uri.parse('$server/whatsapp/setup?userId=$userId'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Replace localhost with your machine IP
        String imageUrl = data['url'].replaceAll('localhost', '127.0.0.1');
        // print(imageUrl);

        return {
          'url': imageUrl,
          'message': data['message'],
        };
      } else {
        return {'error': 'QR code not received: ${response.statusCode}'};
      }
    } catch (e) {
      return {'error': 'Exception occurred: $e'};
    }
  }

  Future<List<Map<String, dynamic>>> getWhatsappgroup(String userId) async {
    try {
      final res =
      await http.get(Uri.parse('$server/whatsapp/groups?userId=$userId'));

      if (res.statusCode == 200) {
        List data = jsonDecode(res.body);

        // Ensure each item is cast as Map<String, dynamic>
        List<Map<String, dynamic>> groupList =
        data.cast<Map<String, dynamic>>();
        return groupList;
      } else {
        // Return empty list on non-200 response
        return [];
      }
    } catch (e) {
      print('Error fetching groups: $e');
      return [];
    }
  }

  Future<bool?> logoutWhatsApp(String userId) async {
    try {
      final res =
      await http.get(Uri.parse('$server/whatsapp/logout?userId=$userId'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['success'] == "Sucessfully Logged Out Whatsapp") {
          print(data);
          return true;
        }
        return false;
      }
      return false;
    } catch (e) {
      print(e.toString());
      return false;
    }
  }

  Future<bool?> checkWhatsAppLogin(String userId) async {
    try {
      final res =
      await http.get(Uri.parse('$server/whatsapp/status?userId=$userId'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['status'] == "True") {
          return true;
        }
        return false;
      }
      return false;
    } catch (e) {
      print(e.toString());
      return false;
    }
  }


  Future<bool?> storeGroups(String userId, List readGroups, List sendGrpups) async {
    try {
      final res = await http.put(
          Uri.parse("$server/db/update-whatsapp-data?userId=$userId"),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            'readGroups': readGroups,
            'sendGroups': sendGrpups
          })
      );

      if (res.statusCode == 200) {
        List<dynamic> groups=[];
        print(readGroups);
        readGroups.forEach((e) => e['state']==true?groups.add(e['id']):null);
        print("Groups:$groups");

        await storeGroupsOnServer(userId, groups);

        return true;
      }
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }


  Future<Map<String, dynamic>?> getGroups(String userId) async {
    try {
      final res = await http.get(
          Uri.parse("$server/db/get-whatsapp-data?userId=$userId"));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
      print(data);
        return data;
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }
  Future<void> storeGroupsOnServer(String userId, List groups) async {
    try {
      final res = await http.post(
          Uri.parse(
              "${Whatsapp.server}/whatsapp/setGroups?userId=$userId"),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({"groups": groups}));
      if (res.statusCode == 200) {
        print(jsonDecode(res.body));
      }
    } catch (e) {
      print(e.toString());
    }
  }
}
