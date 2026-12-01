import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../constants/app_constants.dart';
import '../providers/app_providers.dart';

/// Manages Google UMP Consent SDK and AdMob initialization.
class AdsService {
  AdsService._();

  static bool _initialized = false;

  static String get bannerAdUnitId => kDebugMode
      ? AppConstants.debugBannerAdUnitId
      : AppConstants.releaseBannerAdUnitId;

  /// Requests UMP consent (if required) and initializes MobileAds.
  static Future<void> initializeWithConsent() async {
    if (_initialized) return;
    try {
      final params = ConsentRequestParameters();
      final completer = Completer<void>();

      ConsentInformation.instance.requestConsentInfoUpdate(
        params,
        () async {
          if (await ConsentInformation.instance.isConsentFormAvailable()) {
            ConsentForm.loadAndShowConsentFormIfRequired((_) {
              if (!completer.isCompleted) completer.complete();
            });
          } else {
            if (!completer.isCompleted) completer.complete();
          }
        },
        (FormError error) {
          debugPrint('UMP consent info error: ${error.message}');
          if (!completer.isCompleted) completer.complete();
        },
      );

      await completer.future.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );

      await MobileAds.instance.initialize();
      _initialized = true;
    } catch (e) {
      debugPrint('Ads initialization error: $e');
    }
  }
}

/// Small, non-intrusive banner ad widget.
/// Automatically hides when Pro is active or if ad fails to load.
/// Never placed on entry screens or covering buttons.
class SafeBannerAd extends ConsumerStatefulWidget {
  const SafeBannerAd({super.key});

  @override
  ConsumerState<SafeBannerAd> createState() => _SafeBannerAdState();
}

class _SafeBannerAdState extends ConsumerState<SafeBannerAd> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadIfNeeded();
  }

  Future<void> _loadIfNeeded() async {
    if (ref.read(isProProvider)) return;
    await AdsService.initializeWithConsent();
    if (!mounted || ref.read(isProProvider)) return;

    final ad = BannerAd(
      adUnitId: AdsService.bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (mounted) {
            setState(() {
              _bannerAd = ad as BannerAd;
              _isLoaded = true;
            });
          } else {
            ad.dispose();
          }
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('Banner ad failed: ${error.message}');
        },
      ),
    );
    await ad.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(isProProvider);
    if (isPro || !_isLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }

    return SafeArea(
      top: false,
      child: Container(
        alignment: Alignment.center,
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }
}
