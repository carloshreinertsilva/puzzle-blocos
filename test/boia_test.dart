import 'dart:io';

import 'package:puzzle_blocos/ui/capi_arte.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('item em camadas tem a imagem inteira e a da frente', () {
    final camadas = ItemArte.todos.entries.where((e) => e.value.camadas);
    expect(camadas.map((e) => e.key), contains('boia'));
    for (final e in camadas) {
      expect(File(ItemArte.asset(e.key)).existsSync(), isTrue);
      expect(File(ItemArte.frente(e.key)).existsSync(), isTrue);
    }
  });
}
