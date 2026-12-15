import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_blocos/services/idade_processo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const canal = MethodChannel('capiblocks/abertura');
  final mensagens =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void responder(Object? Function() idade) =>
      mensagens.setMockMethodCallHandler(canal, (call) async => idade());

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    mensagens.setMockMethodCallHandler(canal, null);
  });

  test('a idade do processo quando o código do jogo começou', () async {
    responder(() => 830);
    expect(await idadeDoProcessoMs(Stopwatch()), 830);
  });

  test('processo que já estava no ar há muito tempo não conta como '
      'abertura a frio', () async {
    responder(() => limiteDaIdadeMs - 1);
    expect(await idadeDoProcessoMs(Stopwatch()), limiteDaIdadeMs - 1);
    responder(() => limiteDaIdadeMs);
    expect(await idadeDoProcessoMs(Stopwatch()), isNull);
  });

  test('sem resposta do Android, nada é enviado', () async {
    responder(() => null);
    expect(await idadeDoProcessoMs(Stopwatch()), isNull);
    responder(() => throw PlatformException(code: 'erro'));
    expect(await idadeDoProcessoMs(Stopwatch()), isNull);
    // No handler at all (an Android older than 7, or another platform).
    mensagens.setMockMethodCallHandler(canal, null);
    expect(await idadeDoProcessoMs(Stopwatch()), isNull);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    responder(() => 830);
    expect(await idadeDoProcessoMs(Stopwatch()), isNull);
  });
}
