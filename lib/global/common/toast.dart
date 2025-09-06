import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Enum for different toast message types
enum ToastType { success, error, warning, info }

void showToast({
  required String message,
  ToastType type = ToastType.info,
  ToastGravity gravity = ToastGravity.BOTTOM,
  Toast? length,
}) {
  if (message.trim().isEmpty) return; // Avoid showing empty toast

  // Choose color based on type
  Color bgColor;
  switch (type) {
    case ToastType.success:
      bgColor = Colors.green;
      break;
    case ToastType.error:
      bgColor = Colors.red;
      break;
    case ToastType.warning:
      bgColor = Colors.orange;
      break;
    case ToastType.info:
    default:
      bgColor = Colors.blue;
  }

  Fluttertoast.showToast(
    msg: message,
    toastLength: length ?? Toast.LENGTH_SHORT,
    gravity: gravity,
    timeInSecForIosWeb: 2,
    backgroundColor: bgColor,
    textColor: Colors.white,
    fontSize: 16.0,
  );
}
