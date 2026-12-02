import 'package:flutter/material.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/crave_colors.dart';
import '../widgets/local_data_notice.dart';
import '../widgets/settings_row.dart';

/// Design 29: "Your kitchen" and the entry points to the settings screens.
/// Backup and restore and Recently deleted are added when those screens exist.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = context.colors;
    Widget chevron() => Icon(Icons.chevron_right, color: colors.textPrimary);
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          children: [
            const SizedBox(height: AppSpacing.medium),
            Text('Profile', style: text.headlineLarge),
            const SizedBox(height: AppSpacing.medium),
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: colors.peach,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.person_outline, color: colors.textPrimary),
                ),
                const SizedBox(width: AppSpacing.medium),
                Text('Your kitchen', style: text.headlineSmall),
              ],
            ),
            const SizedBox(height: AppSpacing.component),
            SettingsRow(
              label: 'Preferences',
              trailing: chevron(),
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRouteNames.preferences),
            ),
            SettingsRow(
              label: 'Saved links',
              trailing: chevron(),
              onTap: () =>
                  Navigator.of(context).pushNamed(AppRouteNames.savedLinks),
            ),
            const SizedBox(height: AppSpacing.large),
            const LocalDataNotice(),
          ],
        ),
      ),
    );
  }
}
