// Biblioteca usada: dart:collection (LinkedHashMap): mapa que lembra a ordem
// de inserção, para descartar o registro mais antigo em O(1).
import 'dart:collection';

class _Contagem {
  _Contagem(this.inicio);
  final DateTime inicio;
  int falhas = 0;
}

/// Limita tentativas de login erradas por chave (hash do CPF, nunca o CPF).
///
/// Custo: todas as operações são O(1) (busca em mapa hash), melhor que
/// O(log N). A memória é limitada por [capacidade]: ao encher, descarta o
/// registro mais antigo. Fica em memória: reiniciar o BFF zera as contagens
/// (aceitável no protótipo; para vários servidores, usar um cache comum).
class LimitadorTentativas {
  LimitadorTentativas({
    required this.maxFalhas,
    required this.janela,
    this.capacidade = 10000,
    DateTime Function()? agora,
  }) : _agora = agora ?? DateTime.now;

  final int maxFalhas;
  final Duration janela;
  final int capacidade;
  final DateTime Function() _agora;
  final LinkedHashMap<String, _Contagem> _contagens = LinkedHashMap();

  /// `true` se [chave] já errou [maxFalhas] vezes dentro da janela.
  bool bloqueado(String chave) {
    final c = _vigente(chave);
    return c != null && c.falhas >= maxFalhas;
  }

  /// Soma uma falha para [chave].
  void registrarFalha(String chave) {
    var c = _vigente(chave);
    if (c == null) {
      c = _Contagem(_agora());
      _contagens[chave] = c;
      if (_contagens.length > capacidade) {
        _contagens.remove(_contagens.keys.first);
      }
    }
    c.falhas++;
  }

  /// Zera a contagem de [chave] (login certo).
  void limpar(String chave) => _contagens.remove(chave);

  /// Devolve a contagem se ainda estiver na janela; senão a remove.
  _Contagem? _vigente(String chave) {
    final c = _contagens[chave];
    if (c == null) return null;
    if (_agora().difference(c.inicio) >= janela) {
      _contagens.remove(chave);
      return null;
    }
    return c;
  }
}
