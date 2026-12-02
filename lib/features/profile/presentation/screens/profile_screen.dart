import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../cookbook/presentation/widgets/empty_state.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const EmptyState(
              title: 'Profile',
              message: 'Your profile will appear here.',
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('Saved links'),
              onTap: () =>
                  Navigator.of(context).pushNamed('/cookbook/saved-links'),
            ),
          ],
        ),
      ),
    );
  }
}
