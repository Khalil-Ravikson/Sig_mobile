/// Resposta HTTP já pronta: status + corpo JSON. Não depende de `dart:io`,
/// então a camada de serviço é testável sem servidor.
class Resposta {
  const Resposta(this.status, this.corpo);

  /// Erro no formato `Erro` do contrato: `{codigo, mensagem}`.
  factory Resposta.erro(int status, String codigo, String mensagem) =>
      Resposta(status, {'codigo': codigo, 'mensagem': mensagem});

  final int status;
  final Map<String, Object?> corpo;
}
