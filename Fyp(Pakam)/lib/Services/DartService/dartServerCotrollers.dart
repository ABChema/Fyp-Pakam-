import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fyppakam/Model/User_model.dart';
import 'package:fyppakam/Services/DartService/Whatsapp.dart';
import 'package:http/http.dart ' as http;

class Dartservercotrollers {
  Future<String?> textBriefer(String userId, String details) async {
    //print(details);
    try {
      final res = await http.post(
        Uri.parse('${Whatsapp.server}/text/shorten?userId=$userId'),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "text": details,
        }),
      );
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        return data['shortened_text'];
      } else {
        print("Error occurred: ${res.statusCode}");
        return "Error Occurred";
      }
    } catch (e) {
      print("Exception: ${e.toString()}");
      return e.toString();
    }
  }

  Future<String?> textreplacer(String userId, Map data) async {
    try {
      final res = await http.post(
        Uri.parse('${Whatsapp.server}/text/replace?userId=$userId'),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode(data),
      );

      if (res.statusCode == 200) {
        var result = jsonDecode(res.body);
        print(result);
        return result['updated_text'];
      } else {
        print("Error occurred: ${res.statusCode}");
        return "Error Occurred";
      }
    } catch (e) {
      print("Exception: ${e.toString()}");
      return e.toString();
    }
  }

  Future<bool?> getlinkChecker(String userId, link,
      BuildContext context) async {
    late final res;
    try {
      res = await http.post(
        Uri.parse("${Whatsapp.server}/link/get-link-status?userId=$userId"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "link": link,
        }),
      );
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (data['status'] == "Already shared") {
          print(data);
          return true;
        }
        return false;
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("There is an Error status code ${res.statusCode}"),
        backgroundColor: Colors.red,
      ));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("There is an Error status code ${res.statusCode}"),
        backgroundColor: Colors.red,
      ));
      ;
    }
  }

  Future <bool> getUserStatus(String userId) async {
    try {
      final res = await http.get(
          Uri.parse('${Whatsapp.server}/db/get-profile?userId=$userId'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print(data);
        if (data["introSetup"] == true) {
          return true;
        }
        return false;
      }
      return false;
    }
    catch (e) {
      print(e);

      return false;
    }
  }

  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final res = await http.get(
          Uri.parse('${Whatsapp.server}/db/get-profile?userId=$userId'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print(data);
        return data;
      }
      return null;
    }
    catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<bool> updateUserData(String userId, Map<String, dynamic> user) async {
    try {
      var existingUser = await getUserData(userId);
      var newUser = {};
      if (existingUser != null) {
        newUser = existingUser;
        newUser.remove('_id');
      }
      newUser.addAll(user);
      //  print("Updated Data");

      final res = await http.put(
          Uri.parse('${Whatsapp.server}/db/update-profile?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode(
              newUser
          ));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print("updated data fetched from data base: $data");
        return true;
      }
      return false;
    }

    catch (e) {
      print(e);
      return false;
    }
  }

  Future<void> storeUserData(String userId, UserModel user) async {
    try {
      final res = await http.post(
          Uri.parse('${Whatsapp.server}/db/add-profile?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            "introSetup": true,
            ...user.toMap(),
          })

      );
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print(data);
      }
    } catch (e) {
      print(e);
    }
  }

  Future<bool> shareLink(String userId, String link, bool isWhatsApp,
      bool isTelegram, bool isbitly) async {
    try {
      final res = await http.post(
          Uri.parse('${Whatsapp.server}/link/share-link?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            "isWhatsApp": isWhatsApp,
            "isTelegram": isTelegram,
            "link": link,
            "isBitley": isbitly
          })
      );
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print(data);
        return true;
      }
      print(res.body);
      return false;
    }
    catch (e) {
      print("shareLink:$e");
      return false;
    }
  }

  //Future<String>embedCode(String userId,String ){}
/*  @deprecated
Future<void> setCountsStats(String userId,Map <String,dynamic>countData)async{
  try {
    // Get the existing count_stats data
    Map<String, dynamic>? existingData = await getCountsStats(userId);

    Map<String, dynamic> updatedData = {};

    if (existingData != null) {
      updatedData = existingData;
      updatedData.remove('_id'); // Exclude _id field
    }

    // Merge the new countData into the existing or new data
    // This will overwrite existing keys with new values and add new keys
    updatedData.addAll(countData);
    print("setCountStats updated data: $updatedData");
    final res = await http.put(
      Uri.parse('${Whatsapp.server}/db/update-count_stats?userId=$userId'),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode(updatedData),
    );
    print("setCountStats updated data: $updatedData");
    if (res.statusCode == 200) {
      print(jsonDecode(res.body));
    }
  } catch (e) {
    print(e);
  }
}
@deprecated
Future<Map<String,dynamic>?>getCountsStats(String userId)async{
    try{
      final res = await http.get(Uri.parse('${Whatsapp.server}/db/get-count_stats?userId=$userId'));
      if(res.statusCode==200){
        var data=jsonDecode(res.body);
        // Ensure that _id is not part of the returned map if it exists
        if (data is Map<String, dynamic> && data.containsKey('_id')) {
          data.remove('_id');
        }
        return data;
      }
      return null;
    }
        catch(e){
      print(e);
          return null;
        }


}*/

  Future<void> addCountsStats(String userId, String action, int count) async {
    try {
      final time = "${DateTime
          .now()
          .day}/${DateTime
          .now()
          .month}/${DateTime
          .now()
          .year % 100}";
      final res = await http.put(
          Uri.parse('${Whatsapp.server}/db/update-count_stats?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            action: count,
            "time": time
          })
      );
      if (res.statusCode == 200) {
        print(jsonDecode(res.body));
      }
    }
    catch (e) {
      print(e);
    }
  }

  Future<Map<String, dynamic>?> getCountsStats(String userId,
      {String time = "1d"}) async {
    try {
      final res = await http.get(Uri.parse(
          '${Whatsapp.server}/db/get-count_stats?userId=$userId&time=$time'));
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        // Ensure that _id is not part of the returned map if it exists
        print("get count data: $data");
        return data;
      }
      return null;
    }
    catch (e) {
      print(e);
      return null;
    }
  }

  Future<String?> getEmbededCode(String userId, String link,
      String coupon) async {
    try {
      final res = await http.post(
          Uri.parse('${Whatsapp.server}/link/modify?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            "link": link,
            "coupon": coupon
          })
      );
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        print(data['modified']['updated_link']);
        print(data);
        if (data['modified']['updated_link'] !=
            "Note: No coupon found to modify") {
          return data['modified']['updated_link'];
        }
        return "Note: No coupon found to modify";
      }
      return null;
    }
    catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<String?> getShortLink(String userId, String link, String token) async {
    try {
      final res = await http.post(
          Uri.parse('${Whatsapp.server}/link/convert?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode({
            "link": link,
            "token": token
          })
      );
      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        if (!data["converted"].isEmpty) {
          print(data);
          return data['converted'];
        }
        print(data);
      }
      return null;
    }
    catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<bool?> updateSetiings(String userId, Map<String, dynamic>data) async {
    try {
      final res = await http.put(
          Uri.parse('${Whatsapp.server}/db/update-setting?userId=$userId'),
          headers: {
            "Content-Type": "application/json",
          },
          body: jsonEncode(data)
      );
      print("res:${jsonDecode(res.body)}");
      if (res.statusCode == 200) {
        ;
        var data = jsonDecode(res.body);

        print(data);

        return true;
      }
      return false;
    }
    catch (e) {
      print(e.toString());
      return false;
    }
  }
    Future<Map<String,dynamic>?> getSettings(String userId) async {
      try {
        final res = await http.get(
            Uri.parse('${Whatsapp.server}/db/get-setting?userId=$userId'));
        if(res.statusCode==200){
          var data = jsonDecode(res.body);
          print(data);
          return data;
        }
        return null;

    }
    catch(e){
        print(e.toString());
        return null;
      }

  }


}
