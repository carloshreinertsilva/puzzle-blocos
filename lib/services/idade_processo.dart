import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Past this the process was not started for this opening (a notification
/// or the phone's restart brought it up earlier): not a cold opening.
const limiteDaIdadeMs = 60000;

/// How long the app's process had been alive when the game's own code
/// started ([relogio] runs since then), in milliseconds: the part of the
/// opening spent on Android starting the app, its libraries and Flutter's
/// engine. Android only (android/.../MainActivity.kt answers); null
/// anywhere else, when it can't be told, or when the process is older than
/// [limiteDaIdadeMs].
Future<int?> idadeDoProcessoMs(Stopwatch relogio) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
  try {
    final agora = await _canal.invokeMethod<int>('idadeDoProcesso');
    if (agora == null) return null;
    final idade = agora - relogio.elapsedMilliseconds;
    return idade >= 0 && idade < limiteDaIdadeMs ? idade : null;
  } catch (_) {
    // Just a number for the statistics: never stops the game.
    return null;
  }
}

const _canal = MethodChannel('capiblocks/abertura');
