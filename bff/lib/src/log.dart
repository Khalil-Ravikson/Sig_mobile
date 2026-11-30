// Biblioteca usada: dart:io (stdout).
import 'dart:io';

/// Função de log injetável (nos testes, trocamos por uma lista).
typedef Log = void Function(String mensagem);

/// Log de uma linha no terminal/Docker, com data em UTC.
///
/// REGRA (LGPD): quem chama NUNCA passa CPF, senha, token nem corpo de
/// requisição. Só método, rota, status e duração.
void logNoTerminal(String mensagem) {
  stdout.writeln('${DateTime.now().toUtc().toIso8601String()} $mensagem');
}
