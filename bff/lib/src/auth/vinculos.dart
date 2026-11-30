import '../sigws/resultado_sigws.dart';

/// Vínculo no formato do contrato do app (`mock/openapi.yaml`).
class Vinculo {
  const Vinculo({
    required this.id,
    required this.tipo,
    required this.descricao,
    this.matricula,
  });

  final int id;

  /// `ALUNO`, `PROFESSOR` ou `SERVIDOR`.
  final String tipo;
  final String descricao;
  final String? matricula;

  Map<String, Object?> toJson() => {
    'id': id,
    'tipo': tipo,
    'descricao': descricao,
    'matricula': matricula,
  };
}

/// Deriva os vínculos de uma pessoa.
///
/// PROVISÓRIO (suposição a confirmar com a CTIC): o login do SIGWS só traz o
/// booleano `funcionario`; a rota real de vínculos ainda não é conhecida.
/// Sem `funcionario` = discente; com = servidor.
List<Vinculo> vinculosDe(PessoaAutenticada pessoa) => pessoa.funcionario
    ? const [Vinculo(id: 2, tipo: 'SERVIDOR', descricao: 'Servidor')]
    : const [Vinculo(id: 1, tipo: 'ALUNO', descricao: 'Discente')];
