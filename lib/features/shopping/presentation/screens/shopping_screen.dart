import '../../../../core/theme/crave_colors.dart';
import 'package:flutter/material.dart';

import '../../../cookbook/presentation/widgets/empty_state.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        child: EmptyState(
          title: 'Shopping',
          message: 'Your shopping list is empty.',
        ),
      ),
    );
  }
}
