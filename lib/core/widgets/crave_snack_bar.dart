import 'package:flutter/material.dart';

/// Every message bar in the app goes away by itself after 3 seconds.
/// Flutter keeps a bar with a button (like Undo) on screen until it is
/// swiped away, so this turns that off.
SnackBar craveSnackBar({
  required Widget content,
  SnackBarAction? action,
  EdgeInsetsGeometry? margin,
}) => SnackBar(
  content: content,
  action: action,
  margin: margin,
  behavior: margin == null ? null : SnackBarBehavior.floating,
  duration: const Duration(seconds: 3),
  persist: false,
);
