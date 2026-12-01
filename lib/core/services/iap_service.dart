import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../constants/app_constants.dart';
import '../providers/app_providers.dart';

/// Handles Google Play Billing for the one-time Pro upgrade.
class IapService {
  IapService(this._ref) {
    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdated,
      onError: (Object error) {
        debugPrint('IAP stream error: $error');
      },
    );
  }

  final Ref _ref;
  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  Future<bool> isStoreAvailable() => _iap.isAvailable();

  Future<ProductDetails?> fetchProProduct() async {
    final available = await _iap.isAvailable();
    if (!available) return null;
    final response =
        await _iap.queryProductDetails({AppConstants.proProductId});
    if (response.productDetails.isEmpty) return null;
    return response.productDetails.first;
  }

  Future<bool> buyPro() async {
    final product = await fetchProProduct();
    if (product == null) return false;
    final param = PurchaseParam(productDetails: product);
    return _iap.buyNonConsumable(purchaseParam: param);
  }

  Future<void> restorePurchases() async {
    final available = await _iap.isAvailable();
    if (!available) return;
    await _iap.restorePurchases();
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != AppConstants.proProductId) continue;

      if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        await _ref.read(isProProvider.notifier).setPro(true);
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  void dispose() {
    _subscription?.cancel();
  }
}

final iapServiceProvider = Provider<IapService>((ref) {
  final service = IapService(ref);
  ref.onDispose(service.dispose);
  return service;
});
