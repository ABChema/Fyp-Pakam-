import 'package:flutter/material.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
class layoutBuilder extends StatelessWidget {

  final Widget mobileScreen;
  final Widget desktopScreen;
  final Widget webScreen;
  final Widget rotatedScreen;

  const layoutBuilder({super.key, required this.mobileScreen,required this.desktopScreen,required this.webScreen,required this.rotatedScreen});
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {

      if(kIsWeb){
        return webScreen;
      }
      else if(Platform.isWindows||Platform.isLinux|| Platform.isLinux){
        return desktopScreen;
      }
      else if (constraints.maxWidth<600){
        return mobileScreen;
      }
      else if(Platform.isAndroid || Platform.isIOS && constraints.maxWidth>600){
        return rotatedScreen;
      }
      else {
        return desktopScreen;
      }
    },);
  }
}
