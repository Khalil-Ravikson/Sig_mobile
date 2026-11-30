/// Prepara o objeto bruto do SIGWS para o modo DEBUG (`BFF_DEBUG=true`).
///
/// Mantém o formato e os campos, mas esconde o que identifica a pessoa por
/// si só: o CPF vira `***.456.789-**` e o hash do CPF (um MD5, que se
/// descobre por força bruta) é omitido. Os demais campos seguem como vieram;
/// por isso o modo debug nunca vai para produção.
Map<String, Object?> mascararBruto(Map<String, Object?> bruto) {
  final copia = Map<String, Object?>.of(bruto);
  final cpf = copia['cpf_cnpj'];
  if (cpf is String) copia['cpf_cnpj'] = _mascararCpf(cpf);
  if (copia.containsKey('cpf_cnpj_hash')) {
    copia['cpf_cnpj_hash'] = '[omitido]';
  }
  return copia;
}

/// O SIGWS perde o zero à esquerda (10 dígitos); completa para 11 antes.
String _mascararCpf(String valor) {
  final d = valor.replaceAll(RegExp(r'\D'), '').padLeft(11, '0');
  if (d.length != 11) return '[cpf fora do padrão]';
  return '***.${d.substring(3, 6)}.${d.substring(6, 9)}-**';
}
