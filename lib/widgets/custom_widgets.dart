import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

abstract class UiHelper{
  static CustomTextField(String label,TextEditingController controller,String hintText,bool obscureText, IconData iconData){
    return TextField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Color(0xFF9E9E9E)),
        labelText: label,
        labelStyle: TextStyle(color: Color(0xFFE0E0E0)),
        suffixIcon: Icon(iconData,color: Color(0xFF00E5FF),),
        filled: true,
        fillColor: Color(0xFF1E1E1E),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF00E5FF)),
          borderRadius: BorderRadius.circular(15)
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF3A3A3A)),
          borderRadius: BorderRadius.circular(15)
        ),
      ),
    );
  }

  static CustomButton(String text, double height, double width, VoidCallback voidCallBack){
    return ElevatedButton(
        onPressed: (){voidCallBack();},
        style: ElevatedButton.styleFrom(
        fixedSize: Size(width, height),
          backgroundColor: Color(0xFF00E5FF),
          foregroundColor: Color(0xFF000000),
            shadowColor: Color(0xFF00E5FF),
          elevation: 8,
          side: BorderSide(
            color: Colors.black
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15)
          )
        ),
        child: Text(text));
  }

  static Future<void> CustomAlertBox(BuildContext context, String title, String content) {
    return showDialog(
      context: context,
      barrierDismissible: false, // optional: force tap "OK"
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

}