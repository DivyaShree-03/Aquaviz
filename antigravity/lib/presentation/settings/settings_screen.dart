import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/layout/content_frame.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/utils/haptic_utils.dart';
import '../auth/login_controller.dart';
import '../common/widgets/custom_card.dart';
import '../home/home_controller.dart';
import 'settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  final bool showAppBar;

  const SettingsScreen({super.key, this.showAppBar = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeState = ref.watch(themeNotifierProvider);
    final settingsState = ref.watch(settingsProvider);

    final valueStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.textTheme.bodySmall?.color,
    );

    final body = SingleChildScrollView(
      child: ContentFrame.narrow(
        verticalPadding: AppTheme.spacingM,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display Section
            _buildSectionHeader(context, 'Display', isDark),
            const SizedBox(height: AppTheme.spacingS),
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      themeState.isDarkMode
                          ? Icons.dark_mode_outlined
                          : Icons.light_mode_outlined,
                    ),
                    title: const Text('Dark mode'),
                    subtitle: const ReadableText(
                      child: Text('Switch between light and dark themes'),
                    ),
                    value: themeState.isDarkMode,
                    onChanged: (value) {
                      unawaited(HapticUtils.lightImpact());
                      unawaited(
                        ref.read(themeNotifierProvider.notifier).setDarkMode(value),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.text_fields),
                    title: const Text('Text size'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(settingsState.textSize.label, style: valueStyle),
                        const SizedBox(width: AppTheme.spacingXS),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => _showTextSizeSheet(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Language and Alerts Section
            _buildSectionHeader(context, 'Language and Alerts', isDark),
            const SizedBox(height: AppTheme.spacingS),
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: const Text('Language'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(settingsState.language, style: valueStyle),
                        const SizedBox(width: AppTheme.spacingXS),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => _showLanguageSheet(context, ref),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    secondary: const Icon(Icons.warning_amber_rounded),
                    title: const Text('Critical level alerts'),
                    subtitle: const ReadableText(
                      child: Text(
                        'Receive alerts when groundwater drops to critical levels',
                      ),
                    ),
                    value: settingsState.criticalLevelAlerts,
                    onChanged: (value) {
                      unawaited(HapticUtils.lightImpact());
                      unawaited(
                        ref
                            .read(settingsProvider.notifier)
                            .setCriticalLevelAlerts(value),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.notifications_outlined),
                    title: const Text('Notification preferences'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showNotificationPreferencesSheet(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Data Section
            _buildSectionHeader(context, 'Data', isDark),
            const SizedBox(height: AppTheme.spacingS),
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.sync),
                    title: const Text('Auto-sync data'),
                    subtitle: const ReadableText(
                      child: Text(
                        'Automatically refresh groundwater station readings',
                      ),
                    ),
                    value: settingsState.autoSyncData,
                    onChanged: (value) {
                      unawaited(HapticUtils.lightImpact());
                      unawaited(
                        ref.read(settingsProvider.notifier).setAutoSyncData(value),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Last updated'),
                    trailing: Text(
                      _formatLastUpdated(settingsState.lastUpdated),
                      style: valueStyle,
                    ),
                    onTap: () => _handleManualSync(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Support Section
            _buildSectionHeader(context, 'Support', isDark),
            const SizedBox(height: AppTheme.spacingS),
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.help_outline),
                    title: const Text('Help and support'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showHelpAndSupportSheet(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About Aquaviz'),
                    trailing: Text('v1.0.0', style: valueStyle),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'Aquaviz',
                        applicationVersion: 'v1.0.0',
                        applicationIcon: Icon(
                          Icons.water_drop,
                          size: 40,
                          color: theme.colorScheme.primary,
                        ),
                        applicationLegalese: '© 2025 Aquaviz',
                        children: const [
                          SizedBox(height: AppTheme.spacingS),
                          ReadableText(
                            child: Text(
                              'Real-time groundwater intelligence and decision-support platform.',
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Separate Log out Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  await HapticUtils.mediumImpact();
                  await ref.read(loginControllerProvider.notifier).logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.criticalColor,
                  side: const BorderSide(color: AppTheme.criticalColor),
                  padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppTheme.spacingXL),
          ],
        ),
      ),
    );

    if (!showAppBar) {
      return body;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: body,
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, bool isDark) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: AppTheme.spacingS),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: isDark ? theme.colorScheme.secondary : theme.colorScheme.primary,
        ),
      ),
    );
  }

  String _formatLastUpdated(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
    final timeFormatted = DateFormat('h:mm a').format(timestamp);

    if (date == today) {
      return 'Today, $timeFormatted';
    }
    if (date == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, $timeFormatted';
    }
    return '${DateFormat('dd MMM').format(timestamp)}, $timeFormatted';
  }

  Future<void> _handleManualSync(BuildContext context, WidgetRef ref) async {
    unawaited(HapticUtils.lightImpact());
    await ref.read(settingsProvider.notifier).markSynced();
    try {
      await ref.read(homeControllerProvider.notifier).refresh();
    } catch (_) {
      // Keep local sync timestamp updated even if remote data refresh fails.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Groundwater data synced')),
      );
    }
  }

  void _showTextSizeSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final currentSize = ref.watch(settingsProvider).textSize;
            final theme = Theme.of(context);

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingM,
                        vertical: AppTheme.spacingS,
                      ),
                      child: Text(
                        'Text size',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    const Divider(height: 1),
                    ...AppTextSize.values.map((size) {
                      final isSelected = currentSize == size;
                      return ListTile(
                        leading: Icon(
                          Icons.text_fields,
                          color: isSelected ? theme.colorScheme.primary : null,
                        ),
                        title: Text(
                          size.label,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check,
                                color: theme.colorScheme.primary,
                              )
                            : null,
                        onTap: () {
                          unawaited(HapticUtils.selectionClick());
                          unawaited(
                            ref.read(settingsProvider.notifier).setTextSize(size),
                          );
                          Navigator.pop(sheetContext);
                        },
                      );
                    }),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showLanguageSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final currentLanguage = ref.watch(settingsProvider).language;
            final theme = Theme.of(context);
            final maxHeight = MediaQuery.sizeOf(context).height * 0.75;

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingM,
                          vertical: AppTheme.spacingS,
                        ),
                        child: Text(
                          'Language',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const Divider(height: 1),
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: kSupportedAppLanguages.length,
                          itemBuilder: (context, index) {
                            final option = kSupportedAppLanguages[index];
                            final isSelected = currentLanguage == option.name;
                            return ListTile(
                              leading: Icon(
                                Icons.language,
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : null,
                              ),
                              title: Text(
                                option.name,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(
                                      Icons.check,
                                      color: theme.colorScheme.primary,
                                    )
                                  : null,
                              onTap: () {
                                unawaited(HapticUtils.selectionClick());
                                unawaited(
                                  ref
                                      .read(settingsProvider.notifier)
                                      .setLanguage(option.name),
                                );
                                Navigator.pop(sheetContext);
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showNotificationPreferencesSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final settingsState = ref.watch(settingsProvider);
            final theme = Theme.of(context);
            final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  padding:
                      const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTheme.spacingM,
                          vertical: AppTheme.spacingS,
                        ),
                        child: Text(
                          'Notification preferences',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        secondary: const Icon(Icons.water_drop_outlined),
                        title: const Text('Threshold breach alerts'),
                        subtitle: const Text(
                          'Alert when stations cross warning thresholds',
                        ),
                        value: settingsState.thresholdBreachAlerts,
                        onChanged: (value) {
                          unawaited(HapticUtils.lightImpact());
                          unawaited(
                            ref
                                .read(settingsProvider.notifier)
                                .setThresholdBreachAlerts(value),
                          );
                        },
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.summarize_outlined),
                        title: const Text('Daily summary digest'),
                        subtitle: const Text(
                          'Receive a daily regional water-level recap',
                        ),
                        value: settingsState.dailySummaryDigest,
                        onChanged: (value) {
                          unawaited(HapticUtils.lightImpact());
                          unawaited(
                            ref
                                .read(settingsProvider.notifier)
                                .setDailySummaryDigest(value),
                          );
                        },
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.sensors_off_outlined),
                        title: const Text('Station offline warnings'),
                        subtitle: const Text(
                          'Notify when monitored DWLR stations stop reporting',
                        ),
                        value: settingsState.stationOfflineWarnings,
                        onChanged: (value) {
                          unawaited(HapticUtils.lightImpact());
                          unawaited(
                            ref
                                .read(settingsProvider.notifier)
                                .setStationOfflineWarnings(value),
                          );
                        },
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.volume_up_outlined),
                        title: const Text('Alert sound'),
                        subtitle: const Text(
                          'Play sound for incoming groundwater alerts',
                        ),
                        value: settingsState.alertSoundEnabled,
                        onChanged: (value) {
                          unawaited(HapticUtils.lightImpact());
                          unawaited(
                            ref
                                .read(settingsProvider.notifier)
                                .setAlertSoundEnabled(value),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showHelpAndSupportSheet(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusLarge),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Help and support',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  const Divider(height: 1),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.sensors),
                    title: Text('DWLR Station Monitoring'),
                    subtitle: Text(
                      'View real-time water table depth, rainfall, and regional trends across monitored stations.',
                    ),
                  ),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.warning_amber_rounded),
                    title: Text('Critical Level Alerts'),
                    subtitle: Text(
                      'Alerts trigger when monitored regions cross critical groundwater depletion thresholds.',
                    ),
                  ),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.sync),
                    title: Text('Data Sync'),
                    subtitle: Text(
                      'Tap "Last updated" anytime in Settings to trigger an immediate data refresh.',
                    ),
                  ),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.mail_outline),
                    title: Text('Contact Support'),
                    subtitle: Text('support@aquaviz.gov.in'),
                  ),
                  const SizedBox(height: AppTheme.spacingS),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
