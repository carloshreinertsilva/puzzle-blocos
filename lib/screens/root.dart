import 'package:flutter/material.dart';

import '../core/modo_vila.dart';
import '../game/game_controller.dart';
import '../game/onboarding.dart';
import '../l10n/idioma.dart';
import '../main.dart';
import '../services/duelo_link.dart';
import '../services/web_url.dart';
import '../ui/palette.dart';
import 'game_screen.dart';
import 'home_screen.dart';
import 'village_screen.dart';

/// Picks where the app opens: the tutorial for a new player, then level 1
/// straight away, and the menu once it is won (or left from the pause),
/// where Capi gives his gift. A challenge link
/// (`?duelo=<seed>&p=<points>[&m=blitz]`) opens that match on top, once;
/// leaving it goes back to wherever the player would normally be.
class Root extends StatefulWidget {
  const Root({super.key, required this.services});
  final AppServices services;

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  void _advance() => setState(() {});

  /// Level 1 is over (won, or left from the pause): the menu from now on.
  bool _primeiraFaseFeita = false;

  /// While a challenge from a link is open, nothing runs underneath it.
  bool _challengeOpen = false;

  @override
  void initState() {
    super.initState();
    // On the web the link is the page address. (On Android a link opens
    // the app through App.onGenerateRoute instead.)
    final convite = DueloConvite.ler(Uri.base);
    if (convite == null) return;
    final seed = convite.semente;
    final target = convite.meta;
    final mode = convite.blitz ? GameMode.blitz : GameMode.duel;
    clearUrlQuery();
    _challengeOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GameScreen(
            services: widget.services,
            mode: mode,
            duelSeed: seed,
            duelTargetScore: target,
            duelRivalName: convite.nome ?? tr('Amigo'),
            dueloId: convite.id,
          ),
        ),
      );
      if (mounted) setState(() => _challengeOpen = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.services.store;
    final Widget child;
    if (_challengeOpen) {
      child = const DecoratedBox(
        key: ValueKey('challenge'),
        decoration: backgroundGradient,
        child: SizedBox.expand(),
      );
    } else if (ModoVila.comecoPendente(store)) {
      // The iPhone starts in Capi's village: the first things are built
      // with obras, then "Jogar" goes to the tutorial and level 1.
      child = VillageScreen(
        key: const ValueKey('comeco-vila'),
        services: widget.services,
        onJogar: () async {
          await store.markSeen(ModoVila.comecoVisto);
          _advance();
        },
      );
    } else if (!Onboarding.tutorialDone(store)) {
      child = GameScreen(
        key: const ValueKey('tutorial'),
        services: widget.services,
        mode: GameMode.tutorial,
        onDone: _advance,
      );
    } else if (!_primeiraFaseFeita && Onboarding.primeiraFase(store)) {
      child = GameScreen(
        key: const ValueKey('primeira-fase'),
        services: widget.services,
        mode: GameMode.levels,
        onDone: () => setState(() => _primeiraFaseFeita = true),
      );
    } else {
      child = HomeScreen(
        key: const ValueKey('home'),
        services: widget.services,
        abrirVila: ModoVila.ativo,
      );
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: child,
    );
  }
}
