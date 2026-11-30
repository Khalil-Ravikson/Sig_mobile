// Biblioteca usada: package:crypto (sha256) e dart:convert (utf8) para gerar
// a chave do limitador a partir do CPF, sem guardar o CPF.
import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../http/resposta.dart';
import '../sigws/resultado_sigws.dart';
import '../sigws/sigws_fachada.dart';
import 'limitador.dart';
import 'token.dart';
import 'vinculos.dart';

/// Casos de uso de autenticação (a "fachada" que o servidor HTTP enxerga).
///
/// Orquestra: validar entrada → limitar tentativas → SIGWS → vínculos → token.
/// Cada passo é um colaborador injetado, então o fluxo cabe em ~40 linhas.
class ServicoAuth {
  ServicoAuth({
    required SigwsFachada sigws,
    required EmissorToken tokens,
    required LimitadorTentativas limitador,
    this.validadeTemporario = const Duration(minutes: 5),
    this.validadeDefinitivo = const Duration(minutes: 15),
    this.incluirDebug = false,
  }) : _sigws = sigws,
       _tokens = tokens,
       _limitador = limitador;

  final SigwsFachada _sigws;
  final EmissorToken _tokens;
  final LimitadorTentativas _limitador;
  final Duration validadeTemporario;
  final Duration validadeDefinitivo;

  /// Modo DEBUG: acrescenta `debugSigws` (objeto mascarado) ao login.
  final bool incluirDebug;

  /// `POST /auth/login`: corpo `{cpf, senha}`.
  Future<Resposta> login(Map<String, Object?> corpo) async {
    final cpf = _soDigitos(corpo['cpf']);
    final senha = corpo['senha'];
    if (cpf.length != 11 || senha is! String || senha.isEmpty) {
      return Resposta.erro(400, 'DADOS_INVALIDOS', 'Informe CPF e senha.');
    }

    final chave = sha256.convert(utf8.encode(cpf)).toString();
    if (_limitador.bloqueado(chave)) {
      return Resposta.erro(
        429,
        'MUITAS_TENTATIVAS',
        'Muitas tentativas. Tente novamente mais tarde.',
      );
    }

    switch (await _sigws.autenticar(cpf: cpf, senha: senha)) {
      case CredenciaisRecusadas():
        _limitador.registrarFalha(chave);
        return Resposta.erro(
          401,
          'CREDENCIAIS_INVALIDAS',
          'CPF ou senha inválidos.',
        );
      case SigwsIndisponivel():
        return Resposta.erro(
          502,
          'SERVICO_INDISPONIVEL',
          'Serviço indisponível no momento.',
        );
      case final PessoaAutenticada pessoa:
        _limitador.limpar(chave);
        final vinculos = vinculosDe(pessoa);
        final token = _tokens.emitir({
          'sub': pessoa.idPessoa,
          'etapa': 'temporario',
          'vinculos': [for (final v in vinculos) v.id],
        }, validadeTemporario);
        return Resposta(200, {
          'nome': pessoa.nome,
          'vinculos': [for (final v in vinculos) v.toJson()],
          'tokenTemporario': token,
          if (incluirDebug && pessoa.bruto != null) 'debugSigws': pessoa.bruto,
        });
    }
  }

  /// `POST /auth/vinculo`: `Authorization: Bearer <temporário>`, corpo
  /// `{vinculoId}`.
  Resposta escolherVinculo(String? bearer, Map<String, Object?> corpo) {
    final dados = bearer == null ? null : _tokens.verificar(bearer);
    if (dados == null || dados['etapa'] != 'temporario') {
      return Resposta.erro(
        401,
        'TOKEN_INVALIDO',
        'Sessão inválida ou expirada.',
      );
    }
    final vinculoId = corpo['vinculoId'];
    final permitidos = dados['vinculos'];
    if (vinculoId is! int ||
        permitidos is! List ||
        !permitidos.contains(vinculoId)) {
      return Resposta.erro(403, 'VINCULO_INVALIDO', 'Vínculo não permitido.');
    }
    final token = _tokens.emitir({
      'sub': dados['sub'],
      'etapa': 'definitivo',
      'vinculo': vinculoId,
    }, validadeDefinitivo);
    return Resposta(200, {
      'token': token,
      'expiraEm': validadeDefinitivo.inSeconds,
    });
  }

  String _soDigitos(Object? valor) =>
      valor is String ? valor.replaceAll(RegExp(r'\D'), '') : '';
}
