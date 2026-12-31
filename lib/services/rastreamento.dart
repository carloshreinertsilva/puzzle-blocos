import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../testing/test_bridge.dart';
import 'plataforma.dart';

/// Apple's tracking permission (App Tracking Transparency), on the iPhone
/// only. ios/Runner/AppDelegate.swift answers. The system draws the question
/// itself: only its sentence is ours (ios/Runner/*.lproj/InfoPlist.strings).
abstract final class Rastreamento {
  @visibleForTesting
  static const canal = MethodChannel('capiblocks/rastreamento');

  /// Whether the system question was never answered and can still show.
  static Future<bool> precisaPedir() async {
    // Browser tests see Capi's screen with `?rastreio=1`.
    if (kTestBridge) return Uri.base.queryParameters['rastreio'] == '1';
    if (!noIPhone) return false;
    try {
      return await canal.invokeMethod<bool>('precisaPedir') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Shows the system question and waits for the answer. The ads SDK reads
  /// the answer on its own; the game treats both the same.
  static Future<void> pedir() async {
    if (!noIPhone) return;
    try {
      await canal.invokeMethod<void>('pedir');
    } catch (_) {
      // Without an answer the ads just go without the identifier.
    }
  }
}
