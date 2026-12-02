import 'analytics_stub.dart'
    if (dart.library.io) 'analytics_firebase.dart'
    as impl;

/// The parameters that are dimensions in Google Analytics (Admin →
/// Custom definitions), plus other categories with numeric values. GA4
/// shows a custom dimension as "(not set)" when the event sent it as a
/// number, so these go as text. Measures (`progress`, `seconds`, `score`…)
/// stay numbers, or their sums and averages would be lost.
const dimensoesDeTexto = {
  'level',
  'passo',
  'attempt',
  'success',
  'revived',
  'rewarded',
  'aceitou',
  'primeira',
  'ligado',
  'permissao',
  'fase',
  'obra',
  'dia',
};

/// The event's parameters as Firebase gets them: the dimensions as text
/// (a yes/no as "1"/"0", like the numbers the game already sends), any
/// other yes/no as 1/0 (Firebase takes only text and numbers).
Map<String, Object> paraFirebase(Map<String, Object> params) => {
  for (final MapEntry(:key, :value) in params.entries)
    key: switch (value) {
      bool b when dimensoesDeTexto.contains(key) => b ? '1' : '0',
      bool b => b ? 1 : 0,
      num n when dimensoesDeTexto.contains(key) => '$n',
      _ => value,
    },
};

/// Where usage statistics go.
abstract interface class AnalyticsBackend {
  void log(String name, Map<String, Object> params);
  Future<void> setEnabled(bool on);
}

/// A backend that can tell Google Ads which campaigns bring players who
/// really play (consent for ad storage and ad user data), never for ad
/// personalization.
abstract interface class MedicaoDeCampanhas {
  Future<void> setMedirCampanhas(bool on);
}

/// Usage statistics: which modes people play, where they give up, how often
/// they come back. Firebase Analytics on Android once it is configured (see
/// `firebase_config.dart`); elsewhere, and while the player has statistics
/// turned off, events go nowhere. Never anything personal: no name, no
/// e-mail, no location.
abstract final class Analytics {
  static AnalyticsBackend? _backend;

  /// Events from before [start] is done: the first screen (the tutorial,
  /// on a first open) shows while Firebase is still starting.
  static List<(String, Map<String, Object>)>? _espera = [];
  static const maxEspera = 50;

  /// Firebase on Android when configured, otherwise nothing. The events
  /// that waited go out once statistics are on (and are dropped when the
  /// player turned them off).
  static Future<void> start({
    required bool enabled,
    Future<AnalyticsBackend?> Function() criar = impl.createFirebaseBackend,
  }) async {
    final backend = await criar();
    if (backend != null) {
      await backend.setEnabled(enabled);
      use(backend);
      await _aplicarCampanhas();
    }
    final fila = _espera ?? const [];
    _espera = null;
    if (!enabled) return;
    for (final (nome, dados) in fila) {
      _backend?.log(nome, dados);
    }
  }

  /// Back to the first open (for tests).
  static void reiniciarEspera() => _espera = [];

  static void use(AnalyticsBackend? backend) => _backend = backend;

  /// Whether campaign measurement is allowed: decided by the ads' consent
  /// (Google's consent message, `admob_service.dart`), which may answer
  /// before or after Firebase starts. Denied until it answers.
  static bool _campanhas = false;
  static bool get medindoCampanhas => _campanhas;

  /// Allows (or denies again) measuring which campaigns bring players: only
  /// where the law does not ask for consent (see `admob_service.dart`).
  /// Ad personalization stays off whatever this says, and with statistics
  /// turned off nothing is collected at all.
  static Future<void> medirCampanhas(bool permitido) async {
    _campanhas = permitido;
    await _aplicarCampanhas();
  }

  static Future<void> _aplicarCampanhas() async {
    if (_backend case final MedicaoDeCampanhas b) {
      await b.setMedirCampanhas(_campanhas);
    }
  }

  /// Whether statistics go anywhere (the settings only offer the switch
  /// then).
  static bool get active => _backend != null;

  static Future<void> setEnabled(bool on) async => _backend?.setEnabled(on);

  static void event(String name, [Map<String, Object> params = const {}]) {
    final backend = _backend;
    if (backend != null) {
      backend.log(name, params);
      return;
    }
    final fila = _espera;
    if (fila != null && fila.length < maxEspera) fila.add((name, params));
  }
}
