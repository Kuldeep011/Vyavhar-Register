import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/iap_service.dart';
import '../../l10n/app_localizations.dart';

Future<void> showProUpgradeDialog(
  BuildContext context,
  WidgetRef ref, {
  String? customMessage,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                size: 32,
                color: Theme.of(ctx).colorScheme.secondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.proRequiredTitle,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close),
                tooltip: l10n.cancel,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            customMessage ?? l10n.freeLimitMessage,
            style: Theme.of(ctx).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.secondaryContainer.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              l10n.proFeaturesDesc,
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () async {
              final ok = await ref.read(iapServiceProvider).buyPro();
              if (ctx.mounted) {
                Navigator.pop(ctx);
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Google Play Billing unavailable in this environment.',
                      ),
                    ),
                  );
                }
              }
            },
            icon: const Icon(Icons.lock_open_rounded),
            label: Text(l10n.upgradeToPro),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () async {
                await ref.read(iapServiceProvider).restorePurchases();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(l10n.restorePurchase),
            ),
          ),
        ],
      ),
    ),
  );
}
