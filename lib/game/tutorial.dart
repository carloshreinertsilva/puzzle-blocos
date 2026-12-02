import '../l10n/idioma.dart';

/// One guided move in the tutorial: what Capi says, the board, the piece
/// in the middle slot and where the hint hand points.
class TutorialStep {
  const TutorialStep({
    required this.line,
    required this.board,
    required this.piece,
    required this.target,
    this.needLines = 0,
  });

  /// What Capi says, in Portuguese as written (translated by [say]).
  final String line;
  String get say => tr(line);

  /// 8 rows: '.' empty, '0'-'6' a block of that color.
  final List<String> board;
  final String piece;
  final (int, int) target;

  /// Lines the move has to clear to count (0 = any placement).
  final int needLines;
}

abstract final class Tutorial {
  /// Two moves, straight to what the game is about: the first piece
  /// already clears a line, the second clears two at once (one of a
  /// level's star challenges). Until 1.18 there were three, the first just
  /// dropping a piece anywhere.
  static const steps = [
    TutorialStep(
      line: 'Oi! Eu sou o Capi. Arraste a peça e complete a fileira!',
      board: [
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
        '........',
        '012..456',
      ],
      piece: 'i20',
      target: (7, 3),
      needLines: 1,
    ),
    TutorialStep(
      line: 'Sumiu! Agora duas de uma vez: vale muito mais!',
      board: [
        '........',
        '........',
        '........',
        '........',
        '........',
        '5.......',
        '645..123',
        '310..562',
      ],
      piece: 'o20',
      target: (6, 3),
      needLines: 2,
    ),
  ];

  static String get retry =>
      tr('Quase! Encaixe a peça onde a mãozinha mostra.');
  static String get done =>
      tr('Você pegou o jeito! Vem que eu te mostro o resto.');
}
