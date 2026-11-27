import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../cookbook/presentation/widgets/empty_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: EmptyState(
          title: 'Profile',
          message: 'Your profile will appear here.',
        ),
      ),
    );
  }
}
