import '../l10n/idioma.dart';
import '../services/progress_store.dart';

/// The collectible hats that Capi can wear.
enum CapiHat {
  helmet(
    'helmet',
    'Capacete de Obra',
    'O clássico capacete amarelo do Capi construtor.',
  ),
  crown('crown', 'Coroa Real', 'Dourada e nobre, digna de um rei dos blocos.'),
  party('party', 'Chapéu de Festa', 'Colorido com confetes e pompom festivo!'),
  chef(
    'chef',
    'Chapéu de Chef',
    'Para quem cozinha as melhores combinações no tabuleiro.',
  ),
  pirate(
    'pirate',
    'Tricórnio Pirata',
    'Ahoy! À caça de estrelas e tesouros pela ilha.',
  ),
  straw(
    'straw',
    'Chapéu de Palha',
    'Fresco e aconchegante para um dia tranquilo na vila.',
  ),
  wizard(
    'wizard',
    'Chapéu de Mago',
    'Místico e estrelado para quem faz mágicas no tabuleiro.',
  ),
  touca('touca', 'Touca de Inverno', 'Quentinha, com pompom.'),
  junino('junino', 'Chapéu Caipira', 'Palha com remendo e fita xadrez.'),
  coroaEstrelas(
    'coroa_estrelas',
    'Coroa de Estrelas',
    'Brilha como o céu da vila à noite.',
    loja: 'Trilha premium do Passe do Capi',
  ),
  vip(
    'vip',
    'Cartola VIP',
    'Elegância de quem joga sem interrupções.',
    loja: 'Vem com Remover anúncios',
  ),
  fundador(
    'fundador',
    'Capacete Fundador',
    'Dourado, com estrela: para quem chegou primeiro à vila.',
    loja: 'Vem com o Pacote Inicial',
  ),
  gorroNatal(
    'gorro_natal',
    'Gorro de Papai Noel',
    'Ho-ho-ho! Vem na hora com o Passe de Natal.',
    loja: 'Vem com o premium do Passe de Natal',
  ),
  chifresRena(
    'chifres_rena',
    'Chifres de Rena',
    'Para puxar o trenó dos blocos.',
    loja: 'Trilha premium do Passe de Natal',
  ),
  arvoreNatal(
    'chapeu_arvore',
    'Chapéu de Árvore de Natal',
    'Para quem completou a árvore da Casa do Capi.',
    loja: 'Complete a árvore da Casa do Capi',
  ),
  melancia(
    'chapeu_melancia',
    'Chapéu de Melancia',
    'Refrescante: vem na hora com o Passe de Verão.',
    loja: 'Vem com o premium do Passe de Verão',
  ),
  coroaAmizade(
    'coroa_amizade',
    'Coroa de Amizade',
    'Corações dourados: 5 amigos na Vila do Capi.',
    loja: 'Convide 5 amigos para jogar',
  );

  const CapiHat(this.id, this._label, this._description, {this._loja});

  final String id;

  /// Names and texts are kept in Portuguese (the translation keys) and
  /// shown in the current language.
  final String _label;
  final String _description;
  String get label => tr(_label);
  String get description => tr(_description);

  /// Hats outside the daily chest say where they come from (shop, pass).
  /// The full catalog, with rarity and price, is in wardrobe.dart.
  final String? _loja;
  String? get loja => _loja == null ? null : tr(_loja);
  bool get exclusivo => _loja != null;

  static CapiHat fromId(String id) => fromIdOrNull(id) ?? helmet;

  static CapiHat? fromIdOrNull(String id) {
    for (final h in values) {
      if (h.id == id) return h;
    }
    return null;
  }

  bool isUnlocked(ProgressStore store) {
    if (this == helmet) return true;
    return store.unlockedHats.contains(id);
  }

  bool isEquipped(ProgressStore store) => store.equippedHat == id;
}
