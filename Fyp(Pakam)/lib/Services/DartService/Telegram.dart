import 'dart:convert';

import 'package:fyppakam/Services/DartService/Whatsapp.dart';
import 'package:http/http.dart' as http;

class Telegram {
  Future<bool> logOutTelegram(String userId) async {
    try {
      final res = await http
          .get(Uri.parse('${Whatsapp.server}/telegram/logout?userId=$userId'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['status'] == "success") {
          return true;
        }
        return false;
      }
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> getStatus(String userId) async {
    try {
      final res = await http
          .get(Uri.parse('${Whatsapp.server}/telegram/status?userId=$userId'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['status'] == "success") {
          print(data);
          return true;
        }
        print(data);
        return false;
      }
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> storeToken(String userId, String token) async {
    try {
      final res = await http.put(
          Uri.parse('${Whatsapp.server}/db/update-token?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({'token': token}));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print("res:$data");
      }
    } catch (e) {
      print(e);
    }
  }
  Future<Map<String, dynamic>?> getCommunities(
      String userId, String token) async {
    try {
      final res = await http.post(
          Uri.parse('${Whatsapp.server}/telegram/communities?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({'token': token}));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['status'] == "success") {
          bool status = await setBotListner(userId, token);
          if (status) {
            await storeToken(userId, token);
            return data;
          }
        }
        return null;
      }
      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<bool> setBotListner(String userId, String token) async {
    try {
      final res = await http.post(
          Uri.parse('${Whatsapp.server}/telegram/setBot?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({'token': token}));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['status'] == "success") {
          print(data);
          return true;
        }
        return false;
      } else {
        print(res.body);
        return false;
      }
    } catch (e) {
      print(e.toString());
      return false;
    }
  }

  Future<bool> storeGroups(
      String userId, List readGroups, List sendGrpups) async {
    try {
      final res = await http.put(
          Uri.parse(
              "${Whatsapp.server}/db/update-telegram-data?userId=$userId"),
          headers: {
            "Content-Type": "application/json",
          },
          body:
              jsonEncode({'readGroups': readGroups, 'sendGroups': sendGrpups}));

      if (res.statusCode == 200) {
        List<dynamic> communityIds = readGroups
            .where((item) => item.containsKey('id')&& item['state']==true)
            .map((item) => {"id": item['id'].toString()})
            .toList();
        //readGroups.forEach((e) => communityIds.add(e['id']),);
        print(communityIds);

        await storeGroupsOnServer(userId, communityIds);
        return true;
      }
      return false;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> storeGroupsOnServer(String userId, List communityIds) async {
    try {
      final res = await http.post(
          Uri.parse(
              "${Whatsapp.server}/telegram/setCommunities?userId=$userId"),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({"communityIds": communityIds}));
      if (res.statusCode == 200) {
        print(jsonDecode(res.body));
      }
    } catch (e) {
      print(e.toString());
    }
  }

  Future<Map<String, dynamic>?> getGroups(String userId) async {
    try {
      final res = await http.get(
          Uri.parse("${Whatsapp.server}/db/get-telegram-data?userId=$userId"));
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

  Future<String?> getToken(String userId) async {
    try {
      final res = await http
          .get(Uri.parse('${Whatsapp.server}/db/get-token?userId=$userId'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['userId'] == userId) {
          return data['token'];
        }
       // print("res:$res");
        return null;
      }
      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<bool> updateToken(String userId, String updatedToken) async {
    try {
      final res = await http.put(
          Uri.parse("${Whatsapp.server}/db/update-token?userId=$userId"),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({'token': updatedToken}));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print(data);
        return true;
      }
      return false;

    } catch (e) {
      print(e);
      return false;
    }
  }
}
