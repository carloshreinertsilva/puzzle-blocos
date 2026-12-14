import 'eventos.dart';

/// The look of the menu and of the game: background, board trimmings and
/// what falls off a cleared line. The rules and the block colors never
/// change with it.
enum Cenario { normal, natal }

abstract final class Cenarios {
  /// Christmas decorations, from December 1 to January 6 (longer than the
  /// gifts of [NatalDoCapi], which run from the 14th to the 25th).
  static const natalComeca = (mes: 12, dia: 1);
  static const natalAcaba = (mes: 1, dia: 6);

  /// Fixes the look whatever the date (browser tests and screenshots).
  static Cenario? fixo;

  static Cenario em(DateTime agora) {
    if (fixo case final f?) return f;
    if (!Eventos.ligados) return Cenario.normal;
    final natal =
        agora.month == natalComeca.mes && agora.day >= natalComeca.dia ||
        agora.month == natalAcaba.mes && agora.day <= natalAcaba.dia;
    return natal ? Cenario.natal : Cenario.normal;
  }

  static Cenario get atual => em(DateTime.now());
}
