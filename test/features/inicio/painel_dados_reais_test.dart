import 'package:flutter_test/flutter_test.dart';
import 'package:siguema_mobile/backend_indisponivel.dart';
import 'package:siguema_mobile/core/error/app_error.dart';
import 'package:siguema_mobile/core/error/result.dart';
import 'package:siguema_mobile/features/auth/domain/resultado_login.dart';
import 'package:siguema_mobile/features/auth/presentation/sessao_provider.dart';
import 'package:siguema_mobile/features/inicio/presentation/inicio_page.dart';
import 'package:siguema_mobile/features/inicio/presentation/painel_debug_provider.dart';

import '../../support/fakes_semestre.dart';
import '../../support/pagina_de_teste.dart';

const _mensagem =
    'Algo deu errado. Tente de novo, fale com a CTIC ou abra um chamado.';

void main() {
  testesObjetoBruto();
  testWidgets('painel de debug mostra dados reais e o erro amigável', (
    tester,
  ) async {
    await abrirPagina(
      tester,
      const InicioPage(),
      repositorio: const BackendIndisponivel(),
      extras: [painelDebugProvider.overrideWithValue(true)],
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('ALPHA · DEBUG'), findsOneWidget);
    expect(find.text('Ana Exemplo Souza'), findsOneWidget);
    expect(find.text('Turmas e notas'), findsOneWidget);
    expect(find.text('Documentos'), findsOneWidget);
    expect(find.text(_mensagem), findsOneWidget);
  });

  testWidgets('sem a flag o painel não aparece', (tester) async {
    await abrirPagina(
      tester,
      const InicioPage(),
      repositorio: SemestreRepositoryFalso.comDados(),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('ALPHA · DEBUG'), findsNothing);
  });

  test(
    'a fachada devolve RecursoIndisponivel em todos os repositórios',
    () async {
      const f = BackendIndisponivel();
      const freq = FrequenciaIndisponivel();
      final resultados = <Result<Object?>>[
        await f.carregarResumo(),
        await f.carregarTurma('t1'),
        await f.carregarDocumentos(),
        await f.carregarAluno(),
        await f.carregarAjuda(),
        await freq.carregarResumo('t1'),
        await freq.carregarAulas('t1'),
      ];
      for (final r in resultados) {
        expect(r, isA<Falha<Object?>>());
        expect((r as Falha<Object?>).erro, isA<RecursoIndisponivel>());
      }
    },
  );
}

void testesObjetoBruto() {
  testWidgets('mostra o objeto do SIGWS quando o BFF o envia', (tester) async {
    final container = await abrirPagina(
      tester,
      const InicioPage(),
      repositorio: const BackendIndisponivel(),
      extras: [painelDebugProvider.overrideWithValue(true)],
    );
    container
        .read(sessaoProvider.notifier)
        .entrou(
          const ResultadoLogin(
            nome: 'Ana Exemplo Souza',
            vinculos: [],
            tokenTemporario: 't',
            debugSigws: {'id_pessoa': 7, 'cpf_cnpj': '***.345.678-**'},
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Objeto do SIGWS (CPF mascarado)'), findsOneWidget);
    expect(find.textContaining('"cpf_cnpj": "***.345.678-**"'), findsOneWidget);
  });
}
