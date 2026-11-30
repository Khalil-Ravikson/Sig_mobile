// Bibliotecas usadas:
// - dart:convert (base64Url, jsonEncode/jsonDecode, utf8): formato do token.
// - package:crypto (Hmac, sha256): assinatura HMAC-SHA256 (única dependência).
import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Emite e verifica tokens assinados do BFF: `base64url(json).assinatura`.
///
/// Custo: O(tamanho do token) por chamada, sem consulta a banco nem lista.
/// Nada de dado pessoal vai no token: só id da pessoa, etapa e vínculos.
class EmissorToken {
  EmissorToken(String segredo, {DateTime Function()? agora})
    : _chave = utf8.encode(segredo),
      _agora = agora ?? DateTime.now;

  final List<int> _chave;
  final DateTime Function() _agora;

  /// Gera um token válido por [validade]. `exp` entra em segundos Unix.
  String emitir(Map<String, Object?> dados, Duration validade) {
    final exp = _agora().add(validade).millisecondsSinceEpoch ~/ 1000;
    final corpo = base64Url.encode(
      utf8.encode(jsonEncode({...dados, 'exp': exp})),
    );
    return '$corpo.${_assinar(corpo)}';
  }

  /// Devolve os dados do token, ou `null` se for inválido ou estiver expirado.
  Map<String, Object?>? verificar(String token) {
    final partes = token.split('.');
    if (partes.length != 2) return null;
    if (!_iguais(utf8.encode(partes[1]), utf8.encode(_assinar(partes[0])))) {
      return null;
    }
    try {
      final dados =
          jsonDecode(utf8.decode(base64Url.decode(partes[0])))
              as Map<String, Object?>;
      final exp = dados['exp'];
      final agora = _agora().millisecondsSinceEpoch ~/ 1000;
      return exp is int && exp > agora ? dados : null;
    } on Object {
      return null;
    }
  }

  String _assinar(String corpo) =>
      base64Url.encode(Hmac(sha256, _chave).convert(utf8.encode(corpo)).bytes);

  /// Comparação em tempo constante (evita ataque por medição de tempo).
  bool _iguais(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diferenca = 0;
    for (var i = 0; i < a.length; i++) {
      diferenca |= a[i] ^ b[i];
    }
    return diferenca == 0;
  }
}
