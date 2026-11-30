import '../auth/token.dart';
import '../http/resposta.dart';

/// Rotas que o app já conhece mas o BFF ainda não entrega (aguardam a CTIC).
/// Para ligar uma de verdade: crie o caso de uso dela, registre no `Servidor`
/// e tire o caminho desta lista. O app e o contrato não mudam.
const rotasPlanejadas = <String>[
  '/semestre',
  '/documentos',
  '/aluno',
  '/ajuda',
];

/// Fachada das rotas de dados (turmas, notas, documentos...).
///
/// Hoje só aplica a REGRA COMUM a todas as rotas protegidas: exige o token
/// definitivo (emitido em `/auth/vinculo`) e responde no formato de erro do
/// contrato. Quando uma rota ganhar implementação, a checagem de sessão em
/// [exigirSessao] é reaproveitada.
class ServicoRecursos {
  ServicoRecursos(this._tokens);

  final EmissorToken _tokens;

  /// Devolve `null` se [bearer] é um token definitivo válido; senão, a
  /// resposta 401 pronta. O(tamanho do token).
  Resposta? exigirSessao(String? bearer) {
    final dados = bearer == null ? null : _tokens.verificar(bearer);
    if (dados == null || dados['etapa'] != 'definitivo') {
      return Resposta.erro(
        401,
        'TOKEN_INVALIDO',
        'Sessão inválida ou expirada.',
      );
    }
    return null;
  }

  /// Rota planejada: com sessão válida responde 501 `RECURSO_INDISPONIVEL`
  /// (o app mostra "Algo deu errado. Tente de novo, fale com a CTIC ou abra
  /// um chamado.").
  Resposta aindaNaoDisponivel(String? bearer) =>
      exigirSessao(bearer) ??
      Resposta.erro(
        501,
        'RECURSO_INDISPONIVEL',
        'Esta função ainda não está disponível. Tente de novo, fale com a '
            'CTIC ou abra um chamado.',
      );
}
