import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Regra de segurança (auditoria AUD-02): o painel de dados reais e as
// substituições do BFF de debug só podem existir na entrada de desenvolvimento.
// Homologação, produção e o alfa de demonstração não podem referenciá-los.
void main() {
  const entradasProibidas = [
    'lib/main_homologacao.dart',
    'lib/main_producao.dart',
    'lib/main_alpha.dart',
  ];
  const termosProibidos = ['backendOverrides', 'painelDebugProvider'];

  for (final caminho in entradasProibidas) {
    test('$caminho não usa o backend de debug nem o painel', () {
      final arquivo = File(caminho);
      expect(arquivo.existsSync(), isTrue, reason: 'arquivo não encontrado');
      final conteudo = arquivo.readAsStringSync();
      for (final termo in termosProibidos) {
        expect(
          conteudo.contains(termo),
          isFalse,
          reason: '$caminho não pode usar $termo',
        );
      }
    });
  }
}
