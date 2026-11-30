// Bibliotecas usadas:
// - dart:io (HttpClient, ContentType): chamada HTTP, sem pacote externo.
// - dart:convert (jsonEncode/jsonDecode, utf8): corpo JSON.
// - dart:async (TimeoutException via .timeout): limite de tempo.
import 'dart:convert';
import 'dart:io';

import 'mascara_debug.dart';
import 'resultado_sigws.dart';
import 'sigws_fachada.dart';

/// Implementação real da [SigwsFachada]: `POST` JSON no SIGWS.
///
/// O `apptoken` vive só aqui (servidor) e nunca vai para o app.
class SigwsHttp implements SigwsFachada {
  SigwsHttp({
    required String url,
    required String appName,
    required String appToken,
    HttpClient? cliente,
    this.incluirBruto = false,
    Duration limite = const Duration(seconds: 10),
  }) : _url = Uri.parse(url),
       _appName = appName,
       _appToken = appToken,
       _limite = limite,
       _cliente = cliente ?? HttpClient();

  /// Modo DEBUG: devolve o objeto (mascarado) em [PessoaAutenticada.bruto].
  final bool incluirBruto;

  final Uri _url;
  final String _appName;
  final String _appToken;
  final Duration _limite;
  final HttpClient _cliente;

  @override
  Future<ResultadoSigws> autenticar({
    required String cpf,
    required String senha,
  }) async {
    try {
      final req = await _cliente.postUrl(_url).timeout(_limite);
      req.headers
        ..contentType = ContentType.json
        ..set('appname', _appName)
        ..set('apptoken', _appToken);
      req.write(jsonEncode({'login': cpf, 'senha': senha}));
      final resp = await req.close().timeout(_limite);
      final corpo = await resp.transform(utf8.decoder).join().timeout(_limite);
      return _interpretar(resp.statusCode, corpo);
    } on Object {
      // Rede, tempo, JSON ruim: tudo vira "indisponível". Sem detalhe no
      // log, porque a exceção pode carregar a URL ou o corpo.
      return const SigwsIndisponivel();
    }
  }

  /// Regra observada no teste real: 200 = ok; 400 = credencial recusada.
  ResultadoSigws _interpretar(int status, String corpo) {
    if (status == 400) return const CredenciaisRecusadas();
    if (status != 200) return const SigwsIndisponivel();
    final json = jsonDecode(corpo) as Map<String, Object?>;
    final id = json['id_pessoa'];
    final nome = json['nome'];
    if (id is! int || nome is! String) return const SigwsIndisponivel();
    return PessoaAutenticada(
      idPessoa: id,
      nome: nome,
      funcionario: json['funcionario'] == true,
      bruto: incluirBruto ? mascararBruto(json) : null,
    );
  }
}
