// Ponto de entrada do BFF. Só MONTA as peças e sobe o servidor.
// Biblioteca usada: dart:io (exit, stderr).
import 'dart:io';

import 'package:siguema_bff/siguema_bff.dart';

Future<void> main() async {
  final Config config;
  try {
    config = Config.carregar();
  } on ConfigInvalida catch (e) {
    stderr.writeln(e);
    exit(64);
  }

  final tokens = EmissorToken(config.segredo);
  final auth = ServicoAuth(
    sigws: SigwsHttp(
      url: config.sigwsUrl,
      appName: config.appName,
      appToken: config.appToken,
      incluirBruto: config.debug,
    ),
    tokens: tokens,
    limitador: LimitadorTentativas(
      maxFalhas: config.maxFalhas,
      janela: config.janelaFalhas,
    ),
    incluirDebug: config.debug,
  );

  final servidor = await Servidor(
    auth,
    ServicoRecursos(tokens),
  ).iniciar('0.0.0.0', config.porta);
  logNoTerminal('BFF no ar na porta ${servidor.port}');
  if (config.debug) {
    logNoTerminal(
      'ATENCAO: BFF_DEBUG ligado; o login devolve o objeto do SIGWS '
      '(CPF mascarado). Nunca use em producao.',
    );
  }
  if (config.segredoTemporario) {
    logNoTerminal(
      'AVISO: sem BFF_SEGREDO; tokens deixam de valer ao reiniciar.',
    );
  }
}
