import 'package:flutter/material.dart';

class IngredientEntryControllers {
  IngredientEntryControllers({String amount = '', String name = ''})
    : amount = TextEditingController(text: amount),
      name = TextEditingController(text: name);

  final TextEditingController amount;
  final TextEditingController name;

  void dispose() {
    amount.dispose();
    name.dispose();
  }
}
