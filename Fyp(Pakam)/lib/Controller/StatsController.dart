import 'package:firebase_auth/firebase_auth.dart';
import 'package:fyppakam/Services/DartService/dartServerCotrollers.dart';
import 'package:get/get.dart';

class Statscontroller extends GetxController {
  User? user = FirebaseAuth.instance.currentUser;
  var count = 0.obs;

  void setTextBriefer(int updatedCount) async {
    count.value = updatedCount;
   // Map<String, dynamic> linkConverter = {'textBriefer': updatedCount};
    print("linkBriefer:$updatedCount");
    await Dartservercotrollers().addCountsStats(user!.uid,"textBriefer",count.value);
  }

  void setTextReplacer(int updatedCount) async {
    count.value = updatedCount;
    //Map<String, dynamic> textReplacer = {'textReplacer': updatedCount};
    print("textReplacer:$updatedCount");
    await Dartservercotrollers().addCountsStats(user!.uid,"textReplacer",count.value);
  }

  void setLinkChecker(int updatedCount) async {
    count.value = updatedCount;
    //Map<String, dynamic> linkChecker = {'linkChecker': updatedCount};
    print("linkChecker:$updatedCount");
    await Dartservercotrollers().addCountsStats(user!.uid, "linkChecker",count.value);
  }

  void setShareLink(int updatedCount) async {
    count.value = updatedCount;
    //Map<String, dynamic> shareLink = {'shareLink': updatedCount};
    print("shareLink:$updatedCount");
    await Dartservercotrollers().addCountsStats(user!.uid, "shareLink",count.value);
  }
  void setLinkConvert(int updatedCount)async{
    count.value = updatedCount;
    //Map<String, dynamic> linkConverter = {'linkConverter': updatedCount};
    print("linkConverter:$updatedCount");
    await Dartservercotrollers().addCountsStats(user!.uid, "linkConverter",count.value);
  }
  void setEmbedCode(int updatedCount)async{
    count.value = updatedCount;
    Map<String, dynamic> embedCode = {'embedCode': updatedCount};
    print("embedCode:$updatedCount");
    await Dartservercotrollers().addCountsStats(user!.uid, "embedCode",count.value);
  }
  int getEmbedCode(){
    return count.value;
  }
  int getLinkConvert() {
    return count.value;
  }

  int getShareLink() {
    return count.value;
  }

  int getTextReplacer() {
    return count.value;
  }

  int getLinkChecker() {
    return count.value;
  }

  int getTextBriefer() {
    return count.value;
  }
}
