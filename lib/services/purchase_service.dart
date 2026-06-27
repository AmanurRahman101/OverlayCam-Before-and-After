import 'package:flutter/foundation.dart';

/// PLACEHOLDER monetization service.
///
/// In a later phase this will be backed by RevenueCat (`purchases_flutter`):
/// configure the SDK with the API key, fetch offerings, call
/// `Purchases.purchasePackage(...)`, and derive [isPro] from the customer's
/// entitlements. For now it just holds an in-memory flag so the paywall flow
/// can be exercised end-to-end.
///
/// TODO(phase-monetization): replace the mock with real RevenueCat calls and
/// persist entitlement state (e.g. shared_preferences cache + restore).
class PurchaseService extends ChangeNotifier {
  bool _isPro = false;

  /// Whether the user has unlocked the pro ("Remove Ads / Unlimited Projects")
  /// entitlement.
  bool get isPro => _isPro;

  /// Initializes the purchase SDK. No-op in the mock.
  Future<void> init() async {
    // TODO(phase-monetization): Purchases.configure(PurchasesConfiguration(...))
  }

  /// Mock purchase: simulates a successful one-time unlock.
  Future<bool> purchasePro() async {
    // Simulate network/store latency.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _isPro = true;
    notifyListeners();
    return true;
  }

  /// Mock restore for previously-purchased entitlements.
  Future<bool> restorePurchases() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    // Mock has nothing to restore unless already purchased this session.
    notifyListeners();
    return _isPro;
  }

  /// Test/debug helper to reset entitlement state.
  @visibleForTesting
  void resetForTesting() {
    _isPro = false;
    notifyListeners();
  }
}
