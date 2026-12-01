import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';

/// Indian Rupee & date formatting helpers.
class Formatters {
  Formatters._();

  static final NumberFormat _inrFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String currency(double amount) {
    if (amount % 1 == 0) {
      return _inrFormat.format(amount);
    }
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 2,
    ).format(amount);
  }

  static String date(int epochMillis, [String localeCode = 'hi']) {
    final dt = DateTime.fromMillisecondsSinceEpoch(epochMillis);
    return DateFormat('dd MMM yyyy', localeCode).format(dt);
  }

  static String eventTypeLabel(AppLocalizations l10n, String type) {
    switch (type) {
      case 'shaadi':
        return l10n.typeShaadi;
      case 'tilak':
        return l10n.typeTilak;
      case 'bhaat':
        return l10n.typeBhaat;
      case 'mundan':
        return l10n.typeMundan;
      case 'grih_pravesh':
        return l10n.typeGrihPravesh;
      default:
        return l10n.typeOther;
    }
  }

  static IconData eventTypeIcon(String type) {
    switch (type) {
      case 'shaadi':
        return Icons.favorite_rounded;
      case 'tilak':
        return Icons.auto_awesome_rounded;
      case 'bhaat':
        return Icons.card_giftcard_rounded;
      case 'mundan':
        return Icons.child_care_rounded;
      case 'grih_pravesh':
        return Icons.home_rounded;
      default:
        return Icons.event_note_rounded;
    }
  }

  static String relationLabel(AppLocalizations l10n, String rel) {
    switch (rel) {
      case 'rishtedar':
        return l10n.relRishtedar;
      case 'mama':
        return l10n.relMama;
      case 'chacha':
        return l10n.relChacha;
      case 'bua':
        return l10n.relBua;
      case 'mausi':
        return l10n.relMausi;
      case 'samdhi':
        return l10n.relSamdhi;
      case 'padosi':
        return l10n.relPadosi;
      case 'dost':
        return l10n.relDost;
      case 'gaon_wale':
        return l10n.relGaonWale;
      default:
        return l10n.relOther;
    }
  }
}
