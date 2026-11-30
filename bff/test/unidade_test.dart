import 'package:siguema_bff/siguema_bff.dart';
import 'package:test/test.dart';

/// Fachada falsa: devolve o resultado combinado, sem rede.
class SigwsFalso implements SigwsFachada {
  SigwsFalso(this.resultado);
  ResultadoSigws resultado;
  int chamadas = 0;

  @override
  Future<ResultadoSigws> autenticar({
    required String cpf,
    required String senha,
  }) async {
    chamadas++;
    return resultado;
  }
}

const _pessoa = PessoaAutenticada(
  idPessoa: 7,
  nome: 'Maria Teste da Silva',
  funcionario: false,
);

ServicoAuth _servico(SigwsFalso sigws, {LimitadorTentativas? limitador}) =>
    ServicoAuth(
      sigws: sigws,
      tokens: EmissorToken('segredo-de-teste'),
      limitador:
          limitador ??
          LimitadorTentativas(
            maxFalhas: 2,
            janela: const Duration(minutes: 15),
          ),
    );

void main() {
  testesDebug();
  group('lerDotenv', () {
    test('ignora comentário e linha vazia, mantém "=" no valor', () {
      final m = lerDotenv('# c\n\nA=1\nB = x=y \nsemigual\n');
      expect(m, {'A': '1', 'B': 'x=y'});
    });
  });

  group('Config.deMapa', () {
    test('lista só os nomes que faltam', () {
      expect(
        () => Config.deMapa({'SIGWS_URL': 'http://x'}),
        throwsA(
          isA<ConfigInvalida>().having(
            (e) => e.mensagem,
            'mensagem',
            allOf(contains('SIGWS_APPNAME'), contains('SIGWS_APPTOKEN')),
          ),
        ),
      );
    });

    test('sem BFF_SEGREDO gera um temporário', () {
      final c = Config.deMapa({
        'SIGWS_URL': 'http://x',
        'SIGWS_APPNAME': 'a',
        'SIGWS_APPTOKEN': 't',
      });
      expect(c.segredoTemporario, isTrue);
      expect(c.segredo, isNotEmpty);
      expect(c.porta, 4020);
    });
  });

  group('EmissorToken', () {
    test('emite e verifica', () {
      final e = EmissorToken('s');
      final t = e.emitir({'sub': 1}, const Duration(minutes: 1));
      expect(e.verificar(t)?['sub'], 1);
    });

    test('rejeita adulterado, outro segredo e expirado', () {
      final e = EmissorToken('s');
      final t = e.emitir({'sub': 1}, const Duration(minutes: 1));
      expect(e.verificar('${t}x'), isNull);
      expect(EmissorToken('outro').verificar(t), isNull);
      expect(e.verificar('lixo'), isNull);

      var agora = DateTime(2026);
      final rel = EmissorToken('s', agora: () => agora);
      final curto = rel.emitir({'sub': 1}, const Duration(seconds: 10));
      agora = agora.add(const Duration(seconds: 11));
      expect(rel.verificar(curto), isNull);
    });
  });

  group('LimitadorTentativas', () {
    test('bloqueia após o máximo e libera depois da janela', () {
      var agora = DateTime(2026);
      final l = LimitadorTentativas(
        maxFalhas: 2,
        janela: const Duration(minutes: 1),
        agora: () => agora,
      );
      l.registrarFalha('a');
      expect(l.bloqueado('a'), isFalse);
      l.registrarFalha('a');
      expect(l.bloqueado('a'), isTrue);
      agora = agora.add(const Duration(minutes: 2));
      expect(l.bloqueado('a'), isFalse);
    });

    test('respeita a capacidade descartando o mais antigo', () {
      final l =
          LimitadorTentativas(
              maxFalhas: 1,
              janela: const Duration(hours: 1),
              capacidade: 2,
            )
            ..registrarFalha('a')
            ..registrarFalha('b')
            ..registrarFalha('c');
      expect(l.bloqueado('a'), isFalse);
      expect(l.bloqueado('c'), isTrue);
    });
  });

  group('ServicoAuth.login', () {
    test('rejeita CPF curto e senha vazia sem chamar o SIGWS', () async {
      final f = SigwsFalso(_pessoa);
      final s = _servico(f);
      expect((await s.login({'cpf': '123', 'senha': 'x'})).status, 400);
      expect((await s.login({'cpf': '00000000001', 'senha': ''})).status, 400);
      expect(f.chamadas, 0);
    });

    test('sucesso devolve nome, vínculos e token temporário', () async {
      final r = await _servico(
        SigwsFalso(_pessoa),
      ).login({'cpf': '000.000.000-01', 'senha': 'x'});
      expect(r.status, 200);
      expect(r.corpo['nome'], 'Maria Teste da Silva');
      expect(
        (r.corpo['vinculos']! as List).single,
        containsPair('tipo', 'ALUNO'),
      );
      expect(r.corpo['tokenTemporario'], isA<String>());
    });

    test('credencial recusada vira 401 e, repetida, 429', () async {
      final f = SigwsFalso(const CredenciaisRecusadas());
      final s = _servico(f);
      final corpo = {'cpf': '00000000001', 'senha': 'x'};
      expect((await s.login(corpo)).status, 401);
      expect((await s.login(corpo)).status, 401);
      expect((await s.login(corpo)).status, 429);
      expect(f.chamadas, 2);
    });

    test('SIGWS fora do ar vira 502', () async {
      final r = await _servico(
        SigwsFalso(const SigwsIndisponivel()),
      ).login({'cpf': '00000000001', 'senha': 'x'});
      expect(r.status, 502);
    });
  });

  group('ServicoAuth.escolherVinculo', () {
    Future<String> temporario(ServicoAuth s) async {
      final r = await s.login({'cpf': '00000000001', 'senha': 'x'});
      return r.corpo['tokenTemporario']! as String;
    }

    test('troca o temporário pelo definitivo', () async {
      final s = _servico(SigwsFalso(_pessoa));
      final r = s.escolherVinculo(await temporario(s), {'vinculoId': 1});
      expect(r.status, 200);
      expect(r.corpo['expiraEm'], 900);
    });

    test('rejeita sem token, vínculo alheio e token definitivo', () async {
      final s = _servico(SigwsFalso(_pessoa));
      final t = await temporario(s);
      expect(s.escolherVinculo(null, {'vinculoId': 1}).status, 401);
      expect(s.escolherVinculo(t, {'vinculoId': 99}).status, 403);
      final definitivo =
          s.escolherVinculo(t, {'vinculoId': 1}).corpo['token']! as String;
      expect(s.escolherVinculo(definitivo, {'vinculoId': 1}).status, 401);
    });
  });
}

void testesDebug() {
  group('mascararBruto', () {
    test('mascara o CPF (com zero perdido) e omite o hash; mantém o resto', () {
      final m = mascararBruto({
        'cpf_cnpj': '1234567890',
        'cpf_cnpj_hash': 'abc',
        'nome': 'Maria Teste',
      });
      expect(m['cpf_cnpj'], '***.345.678-**');
      expect(m['cpf_cnpj_hash'], '[omitido]');
      expect(m['nome'], 'Maria Teste');
    });
  });

  group('debugSigws no login', () {
    test('só aparece com o modo debug ligado', () async {
      final f = SigwsFalso(
        const PessoaAutenticada(
          idPessoa: 7,
          nome: 'Maria Teste',
          funcionario: false,
          bruto: {'nome': 'Maria Teste'},
        ),
      );
      ServicoAuth montar({required bool debug}) => ServicoAuth(
        sigws: f,
        tokens: EmissorToken('s'),
        limitador: LimitadorTentativas(
          maxFalhas: 5,
          janela: const Duration(minutes: 1),
        ),
        incluirDebug: debug,
      );
      const corpo = {'cpf': '00000000001', 'senha': 'x'};
      expect(
        (await montar(debug: false).login(corpo)).corpo,
        isNot(contains('debugSigws')),
      );
      expect((await montar(debug: true).login(corpo)).corpo['debugSigws'], {
        'nome': 'Maria Teste',
      });
    });
  });
}
