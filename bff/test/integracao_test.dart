// Teste de ponta a ponta: um SIGWS FALSO local (porta livre) + BFF real +
// cliente HTTP. Nenhuma rede externa; só dados fictícios.
import 'dart:convert';
import 'dart:io';

import 'package:siguema_bff/siguema_bff.dart';
import 'package:test/test.dart';

void main() {
  late HttpServer sigwsFalso;
  late HttpServer bff;
  late HttpClient cliente;
  late Map<String, String> cabecalhosRecebidos;
  final logs = <String>[];

  setUp(() async {
    cabecalhosRecebidos = {};
    sigwsFalso = await HttpServer.bind('127.0.0.1', 0);
    sigwsFalso.listen((req) async {
      cabecalhosRecebidos = {
        'appname': req.headers.value('appname') ?? '',
        'apptoken': req.headers.value('apptoken') ?? '',
      };
      final corpo =
          jsonDecode(await utf8.decoder.bind(req).join())
              as Map<String, Object?>;
      if (corpo['login'] == '00000000001' && corpo['senha'] == 'certa') {
        req.response
          ..statusCode = 200
          ..write(
            jsonEncode({
              'id_pessoa': 7,
              'nome': 'Maria Teste da Silva',
              'cpf_cnpj': '1',
              'email': 'x@x',
              'nome_mae': 'Fulana',
              'funcionario': false,
            }),
          );
      } else {
        req.response.statusCode = 400;
      }
      await req.response.close();
    });

    final tokens = EmissorToken('segredo-de-teste');
    final auth = ServicoAuth(
      sigws: SigwsHttp(
        url: 'http://127.0.0.1:${sigwsFalso.port}/api/login',
        appName: 'app-teste',
        appToken: 'token-teste',
        limite: const Duration(seconds: 2),
      ),
      tokens: tokens,
      limitador: LimitadorTentativas(
        maxFalhas: 5,
        janela: const Duration(minutes: 1),
      ),
    );
    logs.clear();
    bff = await Servidor(
      auth,
      ServicoRecursos(tokens),
      log: logs.add,
    ).iniciar('127.0.0.1', 0);
    cliente = HttpClient();
  });

  tearDown(() async {
    cliente.close(force: true);
    await bff.close(force: true);
    await sigwsFalso.close(force: true);
  });

  Future<(int, Map<String, Object?>)> chamar(
    String metodo,
    String caminho, {
    Object? corpo,
    String? bearer,
  }) async {
    final req = await cliente.openUrl(
      metodo,
      Uri.parse('http://127.0.0.1:${bff.port}$caminho'),
    );
    if (bearer != null) req.headers.set('authorization', 'Bearer $bearer');
    if (corpo != null) {
      req.headers.contentType = ContentType.json;
      req.write(corpo is String ? corpo : jsonEncode(corpo));
    }
    final resp = await req.close();
    final texto = await utf8.decoder.bind(resp).join();
    return (resp.statusCode, jsonDecode(texto) as Map<String, Object?>);
  }

  test(
    'fluxo completo: login → vínculo, com apptoken só no servidor',
    () async {
      final (s1, login) = await chamar(
        'POST',
        '/auth/login',
        corpo: {'cpf': '00000000001', 'senha': 'certa'},
      );
      expect(s1, 200);
      expect(login.containsKey('nome_mae'), isFalse);
      expect(login.containsKey('email'), isFalse);
      expect(cabecalhosRecebidos, {
        'appname': 'app-teste',
        'apptoken': 'token-teste',
      });

      final (s2, vinculo) = await chamar(
        'POST',
        '/auth/vinculo',
        corpo: {'vinculoId': 1},
        bearer: login['tokenTemporario']! as String,
      );
      expect(s2, 200);
      expect(vinculo['token'], isA<String>());
    },
  );

  test('senha errada: 401 no formato do contrato', () async {
    final (s, corpo) = await chamar(
      'POST',
      '/auth/login',
      corpo: {'cpf': '00000000001', 'senha': 'errada'},
    );
    expect(s, 401);
    expect(corpo['codigo'], 'CREDENCIAIS_INVALIDAS');
  });

  test('SIGWS fora do ar: 502', () async {
    await sigwsFalso.close(force: true);
    final (s, _) = await chamar(
      'POST',
      '/auth/login',
      corpo: {'cpf': '00000000001', 'senha': 'certa'},
    );
    expect(s, 502);
  });

  test('rota inexistente, JSON inválido e /saude', () async {
    expect((await chamar('GET', '/nada')).$1, 404);
    expect((await chamar('POST', '/auth/login', corpo: '{quebrado')).$1, 400);
    expect((await chamar('GET', '/saude')).$1, 200);
  });

  test('rotas futuras: 401 sem sessão definitiva, 501 com ela', () async {
    expect((await chamar('GET', '/semestre')).$1, 401);

    final (_, login) = await chamar(
      'POST',
      '/auth/login',
      corpo: {'cpf': '00000000001', 'senha': 'certa'},
    );
    final temporario = login['tokenTemporario']! as String;
    expect((await chamar('GET', '/semestre', bearer: temporario)).$1, 401);

    final (_, vinculo) = await chamar(
      'POST',
      '/auth/vinculo',
      corpo: {'vinculoId': 1},
      bearer: temporario,
    );
    final (s, corpo) = await chamar(
      'GET',
      '/documentos',
      bearer: vinculo['token']! as String,
    );
    expect(s, 501);
    expect(corpo['codigo'], 'RECURSO_INDISPONIVEL');
  });

  test('o log não contém CPF, senha nem token', () async {
    await chamar(
      'POST',
      '/auth/login',
      corpo: {'cpf': '00000000001', 'senha': 'certa'},
    );
    final todo = logs.join('\n');
    expect(todo, contains('POST /auth/login 200'));
    expect(todo, isNot(contains('00000000001')));
    expect(todo, isNot(contains('certa')));
    expect(todo, isNot(contains('token')));
  });
}
