import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../cookbook/presentation/widgets/empty_state.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: EmptyState(
          title: 'Shopping',
          message: 'Your shopping list is empty.',
        ),
      ),
    );
  }
}
