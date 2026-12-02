import 'package:flutter/material.dart';

class MethodStepControllers {
  MethodStepControllers({String text = ''})
    : id = DateTime.now().microsecondsSinceEpoch.toString(),
      text = TextEditingController(text: text);

  final String id;
  final TextEditingController text;
  final FocusNode focusNode = FocusNode();
  int? timerMinutes;

  void dispose() {
    text.dispose();
    focusNode.dispose();
  }
}
