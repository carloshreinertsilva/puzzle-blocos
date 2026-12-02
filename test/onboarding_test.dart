import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/game/game_controller.dart';
import 'package:puzzle_blocos/game/onboarding.dart';
import 'package:puzzle_blocos/game/tutorial.dart';
import 'package:puzzle_blocos/l10n/en.dart';
import 'package:puzzle_blocos/l10n/es.dart';
import 'package:puzzle_blocos/services/feedback.dart';
import 'package:puzzle_blocos/services/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('a new player gets the tutorial, then the menu with the guide; '
      'modes unlock as levels go up', () async {
    SharedPreferences.setMockInitialValues({});
    final s = await ProgressStore.load();
    expect(Onboarding.tutorialDone(s), isFalse);

    await s.markSeen('tutorial');
    expect(Onboarding.tutorialDone(s), isTrue);
    expect(Onboarding.guiaPendente(s), isTrue);
    // Capi's guide tells about the village: no lines left before level 5.
    expect(Onboarding.pendingNews(s), isEmpty);
    expect(Onboarding.endlessUnlocked(s), isFalse);

    await s.setLevel(Onboarding.dailyAt);
    expect(Onboarding.pendingNews(s), [
      MenuNews.endless,
      MenuNews.obras,
      MenuNews.daily,
    ]);
    await s.markSeen(MenuNews.endless.key);
    expect(Onboarding.pendingNews(s).first, MenuNews.obras);

    await s.markSeen(Onboarding.guiaVisto);
    expect(Onboarding.guiaPendente(s), isFalse);
  });

  test(
    'players from before, who heard the old welcome, get no guide',
    () async {
      SharedPreferences.setMockInitialValues({
        'seen_tutorial': true,
        'seen_news_welcome': true,
        'level': 4,
      });
      expect(Onboarding.guiaPendente(await ProgressStore.load()), isFalse);
    },
  );

  test('players who already played skip the tutorial', () async {
    SharedPreferences.setMockInitialValues({'level': 2});
    expect(Onboarding.tutorialDone(await ProgressStore.load()), isTrue);
  });

  testWidgets('tutorial steps: a miss repeats the step, a hit moves on', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load();
    final c = GameController(
      store: store,
      feedback: GameFeedback(store),
      mode: GameMode.tutorial,
    );
    addTearDown(c.dispose);

    // Two steps only: the first piece already clears a line.
    expect(Tutorial.steps, hasLength(2));
    expect(c.hint, (1, 7, 3));

    // Step 1 needs a line: dropping the piece elsewhere repeats the step.
    c.place(1, 0, 0);
    expect(c.playing, isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(c.tutorialStep, 0);
    expect(c.capiLine, Tutorial.retry);
    final (_, r, col) = c.hint!;
    c.place(1, r, col);
    await tester.pump(const Duration(seconds: 2));
    expect(c.tutorialStep, 1);

    // Step 2: two lines at once, then the tutorial is over.
    final (_, r2, col2) = c.hint!;
    c.place(1, r2, col2);
    await tester.pump(const Duration(seconds: 2));
    expect(c.tutorialFinished, isTrue);
    expect(c.capiLine, Tutorial.done);
    expect(store.hasSeen('tutorial'), isTrue);
  });

  testWidgets('Capi suggests a move after a while without playing', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final store = await ProgressStore.load();
    final c = GameController(
      store: store,
      feedback: GameFeedback(store),
      mode: GameMode.endless,
    );

    // Nothing shows by itself: first the lamp pulses, then it asks.
    expect(c.hint, isNull);
    await tester.pump(GameController.idleHintAfter);
    expect(c.hint, isNull);
    expect(c.hintNudge, isTrue);
    expect(c.hintOffer, isFalse);
    await tester.pump(
      GameController.hintOfferAfter - GameController.idleHintAfter,
    );
    expect(c.hintOffer, isTrue);

    // The lamp gives this game's free hint.
    expect(c.showFreeHint(), isTrue);
    expect(c.hintNudge, isFalse);
    expect(c.hintOffer, isFalse);
    final hint = c.hint;
    expect(hint, isNotNull);
    expect(c.capiReaction, CapiReaction.hint);
    final (slot, row, col) = hint!;
    expect(c.session.canPlace(slot, row, col), isTrue);

    // Touching a piece takes the hint away.
    c.noteActivity();
    expect(c.hint, isNull);

    // Only one free hint per game: the next one is paid.
    expect(c.showFreeHint(), isFalse);
    await tester.pump(GameController.hintOfferAfter);
    expect(c.hint, isNull);
    expect(c.hintOffer, isTrue);
    expect(c.showPaidHint(), isTrue);
    expect(c.hint, isNotNull);
    expect(c.hintOffer, isFalse);
    c.dispose(); // stops the idle clock before the test ends
  });

  test('every tutorial line has English and Spanish', () {
    for (final step in Tutorial.steps) {
      expect(en, contains(step.line));
      expect(es, contains(step.line));
    }
  });
}
