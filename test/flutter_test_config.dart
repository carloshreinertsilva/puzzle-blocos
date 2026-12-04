import 'dart:async';

import 'package:puzzle_blocos/core/eventos.dart';

/// The tests run on any day of the year: no Christmas and no double weekend,
/// except in the tests that turn them on.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Eventos.ligados = false;
  await testMain();
}
