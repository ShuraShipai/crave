import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/crave_colors.dart';
import '../../../../core/widgets/crave_segmented_control.dart';
import '../../../cookbook/presentation/widgets/screen_back_leading.dart';
import '../../application/app_settings_controller.dart';
import '../../domain/app_settings.dart';
import '../widgets/default_portions_stepper.dart';
import '../widgets/local_data_notice.dart';
import '../widgets/settings_row.dart';

/// Design 30: Appearance, Units, default portions and two switches.
class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider.notifier);
    final text = Theme.of(context).textTheme;
    final label = text.bodyMedium?.copyWith(
      color: context.colors.textSecondary,
    );
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        leadingWidth: ScreenBackLeading.width,
        leading: const ScreenBackLeading(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screen,
          0,
          AppSpacing.screen,
          AppSpacing.large,
        ),
        children: [
          Text('Preferences', style: text.headlineLarge),
          const SizedBox(height: AppSpacing.medium),
          Text('Appearance', style: label),
          const SizedBox(height: AppSpacing.element),
          CraveSegmentedControl<ThemeMode>(
            options: const {
              ThemeMode.system: 'System',
              ThemeMode.light: 'Light',
              ThemeMode.dark: 'Dark',
            },
            selected: settings.themeMode,
            onChanged: controller.setThemeMode,
          ),
          const SizedBox(height: AppSpacing.section),
          Text('Units', style: label),
          const SizedBox(height: AppSpacing.element),
          CraveSegmentedControl<MeasurementUnits>(
            options: const {
              MeasurementUnits.metric: 'Metric',
              MeasurementUnits.usCups: 'US cups',
            },
            selected: settings.units,
            onChanged: controller.setUnits,
          ),
          SettingsRow(
            label: 'Default portions',
            trailing: DefaultPortionsStepper(
              value: settings.defaultPortions,
              onChanged: controller.setDefaultPortions,
            ),
          ),
          SettingsRow(
            label: 'Keep screen on while cooking',
            trailing: Switch(
              value: settings.keepScreenOn,
              onChanged: controller.setKeepScreenOn,
            ),
          ),
          SettingsRow(
            label: 'Timer notifications',
            trailing: Switch(
              value: settings.timerNotifications,
              onChanged: controller.setTimerNotifications,
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          const LocalDataNotice(),
        ],
      ),
    );
  }
}
