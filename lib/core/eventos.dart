/// What depends on the date: the Christmas gifts and the double weekend.
abstract final class Eventos {
  /// Off in the tests (which run on any day of the year); the tests of the
  /// events themselves turn it on.
  static bool ligados = true;

  /// On Saturdays and Sundays the levels and the Daily challenge give twice
  /// the stars.
  static bool fimDeSemanaEmDobro(DateTime agora) =>
      ligados && agora.weekday >= DateTime.saturday;
}
