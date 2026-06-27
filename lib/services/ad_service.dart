import 'package:flutter/foundation.dart';

/// PLACEHOLDER ads service.
///
/// In a later phase this will be backed by `google_mobile_ads`: call
/// `MobileAds.instance.initialize()`, load/show banner and interstitial ads,
/// and skip ads entirely when [PurchaseService.isPro] is true.
///
/// TODO(phase-monetization): wire up AdMob, add the App ID to
/// AndroidManifest.xml, and gate ad display behind the pro entitlement.
class AdService {
  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// Initializes the Mobile Ads SDK. No-op in the mock.
  Future<void> init() async {
    // TODO(phase-monetization): await MobileAds.instance.initialize();
    _initialized = true;
  }

  /// Loads/shows an interstitial. No-op in the mock.
  Future<void> showInterstitial({bool isPro = false}) async {
    if (isPro || kDebugMode) return; // Pro users (and debug) see no ads.
    // TODO(phase-monetization): load and show InterstitialAd.
  }
}
