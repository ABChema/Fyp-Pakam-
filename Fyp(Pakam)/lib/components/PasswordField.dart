import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/PsswordController.dart';

class Passwordfield extends StatelessWidget {
  String label;
  TextEditingController controller;
  PasswordController passController;
  Passwordfield({super.key, required this.controller, required this.label,required this.passController});

  @override
  Widget build(BuildContext context) {
    return Obx(() => SizedBox(
      height: 45,
      child: TextField(
        controller: controller,
        obscureText:passController.isTrue.value ,

        decoration: InputDecoration(
            hintText: label,
            suffixIcon:IconButton(onPressed: passController.setObsecure, icon: passController.getIcon()) ,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(width: 2)

            )

        ),
      ),
    ),);
  }
}
