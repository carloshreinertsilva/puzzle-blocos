import 'package:firebase_analytics/firebase_analytics.dart';

import 'analytics.dart';
import 'firebase_app.dart';

Future<AnalyticsBackend?> createFirebaseBackend() async {
  if (!await firebasePronto()) return null;
  try {
    final analytics = FirebaseAnalytics.instance;
    // Statistics only: nothing feeds ad personalization.
    await analytics.setAnalyticsCollectionEnabled(false);
    await analytics.setConsent(
      adStorageConsentGranted: false,
      adUserDataConsentGranted: false,
      adPersonalizationSignalsConsentGranted: false,
      analyticsStorageConsentGranted: true,
    );
    return _FirebaseBackend(analytics);
  } catch (_) {
    // A broken setup must never stop the game.
    return null;
  }
}

class _FirebaseBackend implements AnalyticsBackend, MedicaoDeCampanhas {
  _FirebaseBackend(this._analytics);
  final FirebaseAnalytics _analytics;

  @override
  void log(String name, Map<String, Object> params) {
    _analytics.logEvent(name: name, parameters: paraFirebase(params)).ignore();
  }

  /// Ad storage and ad user data only to measure which campaigns bring
  /// players who play (Google Ads conversions); ad personalization stays
  /// denied always.
  @override
  Future<void> setMedirCampanhas(bool on) async {
    try {
      await _analytics.setConsent(
        adStorageConsentGranted: on,
        adUserDataConsentGranted: on,
        adPersonalizationSignalsConsentGranted: false,
        analyticsStorageConsentGranted: true,
      );
    } catch (_) {
      // Never stops the game.
    }
  }

  @override
  Future<void> setEnabled(bool on) =>
      _analytics.setAnalyticsCollectionEnabled(on);
}
