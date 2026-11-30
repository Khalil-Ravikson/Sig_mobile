import 'resultado_sigws.dart';

/// FACHADA do SIGWS (padrão Facade + inversão de dependência).
///
/// O resto do BFF só conhece esta interface: não sabe de HTTP, cabeçalhos
/// `appname`/`apptoken` nem do formato do JSON legado. Se a API mudar (ou
/// virar outra fonte, como o SIGAA), troca-se a implementação e nada mais.
/// Nos testes usa-se uma implementação falsa, sem rede.
abstract interface class SigwsFachada {
  /// Valida [cpf] (11 dígitos) e [senha]. Nunca lança: erro vira resultado.
  Future<ResultadoSigws> autenticar({
    required String cpf,
    required String senha,
  });
}
