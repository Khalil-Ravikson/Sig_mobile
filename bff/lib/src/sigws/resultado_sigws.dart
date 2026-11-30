/// Resultado de uma tentativa de login no SIGWS.
///
/// `sealed`: o compilador obriga quem usa a tratar os três casos.
sealed class ResultadoSigws {
  const ResultadoSigws();
}

/// Login válido. Guarda SÓ o que o BFF precisa (minimização de dados):
/// nome da mãe, nascimento, e-mail e endereço são descartados no parse.
final class PessoaAutenticada extends ResultadoSigws {
  const PessoaAutenticada({
    required this.idPessoa,
    required this.nome,
    required this.funcionario,
    this.bruto,
  });

  final int idPessoa;
  final String nome;
  final bool funcionario;

  /// Objeto do SIGWS já mascarado; só vem preenchido no modo DEBUG
  /// (`BFF_DEBUG=true`). Em operação normal é `null`.
  final Map<String, Object?>? bruto;
}

/// O SIGWS respondeu que CPF ou senha não valem (HTTP 400 no teste real).
final class CredenciaisRecusadas extends ResultadoSigws {
  const CredenciaisRecusadas();
}

/// Rede, tempo esgotado, status inesperado ou corpo inválido.
final class SigwsIndisponivel extends ResultadoSigws {
  const SigwsIndisponivel();
}
