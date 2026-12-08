import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../main.dart';
import 'palette.dart';
import 'typography.dart';

/// "Restaurar compras", in the Shop and in Settings: asks the store for
/// this account's one-time purchases and says what came back in a window
/// above the sheet (a snack bar would stay hidden behind it).
Future<void> restaurarCompras(
  BuildContext context,
  AppServices services,
) async {
  services.feedback.click();
  final quantas = await services.loja.restaurar();
  if (!context.mounted) return;
  final texto = switch (quantas) {
    null => tr('Não deu para verificar suas compras agora. Tente de novo.'),
    0 => tr(
      'Nenhuma compra para restaurar nesta conta. Estrelas, Kit, Cofrinho '
      'e Passe são usados na hora e não voltam.',
    ),
    final n => trN(
      n,
      'Pronto! {n} compra restaurada.',
      'Pronto! {n} compras restauradas.',
    ),
  };
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF141938),
      title: Text(
        tr('Restaurar compras'),
        style: displayText(20, color: Palette.text),
      ),
      content: Text(texto, style: bodyText(16)),
      actions: [
        Semantics(
          button: true,
          label: tr('Ok'),
          excludeSemantics: true,
          onTap: () => Navigator.of(ctx).pop(),
          child: TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              tr('Ok'),
              style: displayText(16, color: Palette.accent),
            ),
          ),
        ),
      ],
    ),
  );
}
