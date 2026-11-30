// Bibliotecas usadas:
// - dart:io (HttpServer, HttpRequest): servidor HTTP, sem framework externo.
// - dart:convert (jsonDecode/jsonEncode, utf8): corpo JSON.
import 'dart:convert';
import 'dart:io';

import '../auth/servico_auth.dart';
import '../log.dart';
import '../recursos/servico_recursos.dart';
import 'resposta.dart';

/// Dados que um handler precisa: token Bearer e corpo JSON já lido.
class Requisicao {
  const Requisicao({required this.bearer, required this.corpo});
  final String? bearer;
  final Map<String, Object?> corpo;
}

typedef _Handler = Future<Resposta> Function(Requisicao);

/// Servidor HTTP mínimo. Rotas ficam num `Map` ("MÉTODO /caminho"), então
/// achar o handler é O(1), sem cadeia de `if`.
class Servidor {
  Servidor(
    ServicoAuth auth,
    ServicoRecursos recursos, {
    Log log = logNoTerminal,
  }) : _log = log {
    _rotas = {
      'GET /saude': (_) async => const Resposta(200, {'status': 'ok'}),
      'POST /auth/login': (r) => auth.login(r.corpo),
      'POST /auth/vinculo': (r) async =>
          auth.escolherVinculo(r.bearer, r.corpo),
      // Rotas futuras: todas passam pela mesma regra de sessão.
      for (final caminho in rotasPlanejadas)
        'GET $caminho': (r) async => recursos.aindaNaoDisponivel(r.bearer),
    };
  }

  /// Corpo máximo aceito (8 KB): login é minúsculo; barra abuso.
  static const _limiteCorpo = 8 * 1024;

  final Log _log;
  late final Map<String, _Handler> _rotas;

  /// Sobe o servidor em [host]:[porta] (porta 0 = qualquer livre, nos testes).
  Future<HttpServer> iniciar(String host, int porta) async {
    final servidor = await HttpServer.bind(host, porta);
    servidor.listen(_atender);
    return servidor;
  }

  Future<void> _atender(HttpRequest req) async {
    final relogio = Stopwatch()..start();
    final rota = '${req.method} ${req.uri.path}';
    var resposta = Resposta.erro(404, 'NAO_ENCONTRADO', 'Rota inexistente.');
    try {
      final handler = _rotas[rota];
      if (handler != null) {
        final corpo = await _lerCorpo(req);
        resposta = corpo == null
            ? Resposta.erro(400, 'DADOS_INVALIDOS', 'Corpo inválido.')
            : await handler(Requisicao(bearer: _bearer(req), corpo: corpo));
      }
    } on Object {
      resposta = Resposta.erro(500, 'ERRO_INTERNO', 'Erro interno.');
    }
    // Só método, rota, status e duração: nunca CPF, senha, token ou corpo.
    // Registra antes de fechar a resposta, para o log existir quando o
    // cliente terminar de ler.
    _log('$rota ${resposta.status} ${relogio.elapsedMilliseconds}ms');
    req.response
      ..statusCode = resposta.status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(resposta.corpo));
    await req.response.close();
  }

  /// Lê o corpo (até o limite). GET sem corpo vira `{}`; JSON ruim vira `null`.
  Future<Map<String, Object?>?> _lerCorpo(HttpRequest req) async {
    final bytes = <int>[];
    await for (final pedaco in req) {
      bytes.addAll(pedaco);
      if (bytes.length > _limiteCorpo) return null;
    }
    if (bytes.isEmpty) return const {};
    try {
      final json = jsonDecode(utf8.decode(bytes));
      return json is Map<String, Object?> ? json : null;
    } on Object {
      return null;
    }
  }

  String? _bearer(HttpRequest req) {
    final h = req.headers.value(HttpHeaders.authorizationHeader);
    return h != null && h.startsWith('Bearer ') ? h.substring(7) : null;
  }
}
