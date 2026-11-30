// Bibliotecas usadas:
// - dart:convert (base64Url) e dart:math (Random.secure): segredo temporário.
// - dart:io (File, Platform): ler o .env e as variáveis de ambiente.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

/// Erro de configuração. A mensagem cita só NOMES de variáveis, nunca valores.
class ConfigInvalida implements Exception {
  ConfigInvalida(this.mensagem);
  final String mensagem;
  @override
  String toString() => 'ConfigInvalida: $mensagem';
}

/// Lê o texto de um `.env` (`CHAVE=valor`, `#` comenta) e devolve um mapa.
/// Função pura: não toca em disco, por isso é fácil de testar. O(n) no tamanho.
Map<String, String> lerDotenv(String conteudo) {
  final saida = <String, String>{};
  for (final bruta in const LineSplitter().convert(conteudo)) {
    final linha = bruta.trim();
    if (linha.isEmpty || linha.startsWith('#')) continue;
    final i = linha.indexOf('=');
    if (i <= 0) continue;
    saida[linha.substring(0, i).trim()] = linha.substring(i + 1).trim();
  }
  return saida;
}

/// Configuração do BFF. Ambiente > arquivo `.env`.
class Config {
  const Config({
    required this.sigwsUrl,
    required this.appName,
    required this.appToken,
    required this.segredo,
    required this.segredoTemporario,
    this.porta = 4020,
    this.debug = false,
    this.maxFalhas = 5,
    this.janelaFalhas = const Duration(minutes: 15),
  });

  /// Monta a config a partir de [valores] (já mesclados). Pura e testável.
  factory Config.deMapa(Map<String, String> valores) {
    final faltando = [
      for (final k in const ['SIGWS_URL', 'SIGWS_APPNAME', 'SIGWS_APPTOKEN'])
        if ((valores[k] ?? '').isEmpty) k,
    ];
    if (faltando.isNotEmpty) {
      throw ConfigInvalida('Falta no .env: ${faltando.join(', ')}');
    }
    final segredoInformado = valores['BFF_SEGREDO'] ?? '';
    return Config(
      sigwsUrl: valores['SIGWS_URL']!,
      appName: valores['SIGWS_APPNAME']!,
      appToken: valores['SIGWS_APPTOKEN']!,
      segredo: segredoInformado.isEmpty
          ? _segredoAleatorio()
          : segredoInformado,
      segredoTemporario: segredoInformado.isEmpty,
      porta: int.tryParse(valores['BFF_PORTA'] ?? '') ?? 4020,
      debug: (valores['BFF_DEBUG'] ?? '').toLowerCase() == 'true',
    );
  }

  /// Carrega do `.env` (se existir) e das variáveis de ambiente.
  factory Config.carregar({String arquivoEnv = '../.env'}) {
    final arquivo = File(arquivoEnv);
    final doArquivo = arquivo.existsSync()
        ? lerDotenv(arquivo.readAsStringSync())
        : const <String, String>{};
    return Config.deMapa({...doArquivo, ...Platform.environment});
  }

  final String sigwsUrl;
  final String appName;
  final String appToken;

  /// Chave que assina os tokens do BFF.
  final String segredo;

  /// `true` quando não veio `BFF_SEGREDO`: os tokens morrem ao reiniciar.
  final bool segredoTemporario;
  final int porta;

  /// `BFF_DEBUG=true`: o login devolve o objeto do SIGWS (mascarado) em
  /// `debugSigws`. Só para alpha/teste; nunca em produção.
  final bool debug;

  /// Falhas de login permitidas por CPF dentro da [janelaFalhas].
  final int maxFalhas;
  final Duration janelaFalhas;
}

String _segredoAleatorio() {
  final r = Random.secure();
  return base64Url.encode(List<int>.generate(32, (_) => r.nextInt(256)));
}
