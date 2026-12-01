import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/backup_service.dart';
import '../../core/services/export_service.dart';
import '../../core/services/iap_service.dart';
import '../../core/services/lock_service.dart';
import '../../l10n/app_localizations.dart';
import '../shared/pro_upgrade_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);
    final isPro = ref.watch(isProProvider);
    final lockEnabled = ref.watch(appLockEnabledProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTab)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // Pro Card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Card(
              color: isPro
                  ? Colors.green.shade50
                  : Theme.of(context).colorScheme.secondaryContainer.withValues(alpha: 0.4),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isPro
                              ? Icons.verified_rounded
                              : Icons.workspace_premium_rounded,
                          color: isPro
                              ? Colors.green.shade800
                              : Theme.of(context).colorScheme.secondary,
                          size: 28,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isPro ? l10n.proActive : l10n.upgradeToPro,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isPro ? Colors.green.shade900 : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.proFeaturesDesc,
                      style: TextStyle(
                        color: isPro ? Colors.green.shade800 : null,
                      ),
                    ),
                    if (!isPro) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => showProUpgradeDialog(context, ref),
                              child: Text(l10n.upgradeToPro),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => ref
                                .read(iapServiceProvider)
                                .restorePurchases(),
                            child: Text(l10n.restorePurchase),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),

          // Language
          ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(l10n.languageLabel),
            trailing: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'hi', label: Text(l10n.hindi)),
                ButtonSegment(value: 'en', label: Text(l10n.english)),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (s) {
                ref.read(localeProvider.notifier).setLocale(s.first);
              },
            ),
          ),
          const Divider(),

          // App Lock
          SwitchListTile(
            secondary: const Icon(Icons.lock_rounded),
            title: Text(l10n.appLockLabel),
            subtitle: Text(l10n.appLockSubtitle),
            value: lockEnabled,
            onChanged: (val) async {
              if (val) {
                final supported = await LockService.isDeviceSupported();
                if (!supported) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.biometricNotAvailable)),
                    );
                  }
                  return;
                }
                final ok = await LockService.authenticate(l10n.appLockLabel);
                if (ok) {
                  await ref
                      .read(appLockEnabledProvider.notifier)
                      .setEnabled(true);
                }
              } else {
                await ref
                    .read(appLockEnabledProvider.notifier)
                    .setEnabled(false);
              }
            },
          ),
          const Divider(),

          // Full Register Export
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_rounded),
            title: Text('${l10n.exportFullRegister} (${l10n.exportPdf})'),
            onTap: () => _exportFull(context, ref, 'pdf'),
          ),
          ListTile(
            leading: const Icon(Icons.table_chart_rounded),
            title: Text('${l10n.exportFullRegister} (${l10n.exportCsv})'),
            onTap: () => _exportFull(context, ref, 'csv'),
          ),
          const Divider(),

          // Backup & Restore (SAF)
          ListTile(
            leading: const Icon(Icons.backup_rounded),
            title: Text(l10n.backupDatabase),
            subtitle: Text(l10n.backupSubtitle),
            onTap: () async {
              final saved = await BackupService.exportBackup(ref);
              if (saved && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.backupSuccess)),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.restore_page_rounded),
            title: Text(l10n.restoreDatabase),
            subtitle: Text(l10n.restoreSubtitle),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(l10n.restoreDatabase),
                  content: Text(l10n.restoreConfirm),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: Text(l10n.restoreDatabase),
                    ),
                  ],
                ),
              );
              if (confirm != true) return;

              final result = await BackupService.importBackup(ref);
              if (!context.mounted || result == null) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    result ? l10n.restoreSuccess : l10n.invalidBackupFile,
                  ),
                ),
              );
            },
          ),
          const Divider(),

          // Privacy Policy & About
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyPolicy),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const _PrivacyPolicyScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l10n.aboutApp),
            subtitle: Text('${l10n.aboutDesc}\n${l10n.versionLabel}: 1.0.0'),
            isThreeLine: true,
          ),
        ],
      ),
    );
  }

  Future<void> _exportFull(
    BuildContext context,
    WidgetRef ref,
    String format,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    if (!ref.read(isProProvider)) {
      await showProUpgradeDialog(
        context,
        ref,
        customMessage: l10n.proExportMessage,
      );
      return;
    }

    final items = await ref.read(repositoryProvider).getAllEntriesWithEvent();
    if (!context.mounted) return;
    final localeCode = ref.read(localeProvider).languageCode;

    try {
      if (format == 'pdf') {
        await ExportService.exportFullRegisterPdf(
          items: items,
          l10n: l10n,
          localeCode: localeCode,
        );
      } else {
        await ExportService.exportFullRegisterCsv(
          items: items,
          l10n: l10n,
          localeCode: localeCode,
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.shareError)),
        );
      }
    }
  }
}

class _PrivacyPolicyScreen extends StatelessWidget {
  const _PrivacyPolicyScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyPolicy),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new_rounded),
            tooltip: l10n.privacyPolicy,
            onPressed: () {
              launchUrl(
                Uri.parse(AppConstants.privacyPolicyUrl),
                mode: LaunchMode.externalApplication,
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/legal/privacy_policy.md'),
        builder: (ctx, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              snap.data!,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
          );
        },
      ),
    );
  }
}
