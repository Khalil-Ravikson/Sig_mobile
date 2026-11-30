import 'package:flutter_riverpod/misc.dart' show Override;

import 'core/error/app_error.dart';
import 'core/error/result.dart';
import 'features/ajuda/domain/ajuda.dart';
import 'features/ajuda/domain/ajuda_repository.dart';
import 'features/ajuda/presentation/ajuda_view_model.dart';
import 'features/aluno/domain/aluno.dart';
import 'features/aluno/domain/aluno_repository.dart';
import 'features/aluno/presentation/aluno_providers.dart';
import 'features/documentos/domain/documento.dart';
import 'features/documentos/domain/documentos_repository.dart';
import 'features/documentos/presentation/documentos_providers.dart';
import 'features/inicio/presentation/painel_debug_provider.dart';
import 'features/turmas/domain/frequencia_repository.dart';
import 'features/turmas/domain/frequencia_resumo.dart';
import 'features/turmas/domain/pagina_aulas.dart';
import 'features/turmas/domain/resumo_semestre.dart';
import 'features/turmas/domain/semestre_repository.dart';
import 'features/turmas/domain/turma_detalhe.dart';
import 'features/turmas/domain/turma_repository.dart';
import 'features/turmas/presentation/resumo_semestre_provider.dart';
import 'features/turmas/presentation/turma_providers.dart';

/// FACHADA dos dados que o backend ainda NÃO entrega (alpha/debug com o BFF).
///
/// Uma única classe cobre os repositórios de dados (a frequência fica numa
/// classe à parte, porque `carregarResumo` tem outra assinatura). Cada tela continua
/// existindo e, ao carregar, mostra o erro amigável ([RecursoIndisponivel]).
///
/// Como evoluir (sem mexer em tela nem em view model): quando uma rota real
/// existir, crie a implementação dela (`*_api.dart` + Mapper) e remova o
/// repositório correspondente de [backendOverrides]. O que sobrar continua
/// indisponível. Dados reais: login e vínculos (ver `docs/BFF.md`).
class BackendIndisponivel
    implements
        SemestreRepository,
        TurmaRepository,
        DocumentosRepository,
        AlunoRepository,
        AjudaRepository {
  const BackendIndisponivel();

  static const _falha = RecursoIndisponivel();

  @override
  Future<Result<ResumoSemestre>> carregarResumo() async => const Falha(_falha);

  @override
  Future<Result<TurmaDetalhe>> carregarTurma(String id) async =>
      const Falha(_falha);

  @override
  Future<Result<List<Documento>>> carregarDocumentos() async =>
      const Falha(_falha);

  @override
  Future<Result<Aluno>> carregarAluno() async => const Falha(_falha);

  @override
  Future<Result<Ajuda>> carregarAjuda() async => const Falha(_falha);
}

/// Troca os repositórios de dados pela [BackendIndisponivel]. O login (auth)
/// continua real, falando com o BFF.
List<Override> backendOverrides() => [
  semestreRepositoryProvider.overrideWithValue(const BackendIndisponivel()),
  turmaRepositoryProvider.overrideWithValue(const BackendIndisponivel()),
  frequenciaRepositoryProvider.overrideWithValue(
    const FrequenciaIndisponivel(),
  ),
  documentosRepositoryProvider.overrideWithValue(const BackendIndisponivel()),
  alunoRepositoryProvider.overrideWithValue(const BackendIndisponivel()),
  ajudaRepositoryProvider.overrideWithValue(const BackendIndisponivel()),
  painelDebugProvider.overrideWithValue(true),
];

/// Parte da fachada: frequência da turma (mesmo erro amigável).
class FrequenciaIndisponivel implements FrequenciaRepository {
  const FrequenciaIndisponivel();

  @override
  Future<Result<FrequenciaResumo>> carregarResumo(String turmaId) async =>
      const Falha(RecursoIndisponivel());

  @override
  Future<Result<PaginaAulas>> carregarAulas(
    String turmaId, {
    int pagina = 0,
    int tamanho = 20,
  }) async => const Falha(RecursoIndisponivel());
}
