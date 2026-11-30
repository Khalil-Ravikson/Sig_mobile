import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_space.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../rotas.dart';
import '../../../auth/domain/vinculo.dart';
import '../../../auth/presentation/sessao_provider.dart';

/// Função do app e se ela já tem dado real (alpha/debug).
class _Funcao {
  const _Funcao(this.nome, this.icone, this.rota, {this.aba = false});

  final String nome;
  final IconData icone;
  final String rota;

  /// Aba da barra inferior (`go`); as demais abrem por cima (`push`).
  final bool aba;
}

const _funcoes = [
  _Funcao('Turmas e notas', AppIcons.turmas, Rotas.turmas, aba: true),
  _Funcao('Documentos', AppIcons.documentos, Rotas.documentos, aba: true),
  _Funcao('Perfil', AppIcons.perfil, Rotas.perfil),
  _Funcao('Meus dados', AppIcons.meusDados, Rotas.perfilDados),
  _Funcao('Ajuda', AppIcons.ajuda, Rotas.perfilAjuda),
];

/// Painel de ALPHA/DEBUG no Início: mostra os dados reais que o BFF já entrega
/// (login e vínculo) e lista as funções. Cada função abre a tela de verdade;
/// onde o backend ainda não entrega, a tela mostra "Algo deu errado. Tente de
/// novo, fale com a CTIC ou abra um chamado.". Só aparece com
/// `painelDebugProvider` ligado (ver `backendOverrides`).
class PainelDadosReais extends ConsumerWidget {
  const PainelDadosReais({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessao = ref.watch(sessaoProvider);
    final vinculo = sessao.vinculo;

    return Container(
      padding: const EdgeInsets.all(AppSpace.paddingCartao),
      decoration: const BoxDecoration(
        color: AppColors.avisoFundo,
        borderRadius: AppRadius.cartao,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                AppIcons.informacao,
                size: 18,
                color: AppColors.marinho,
              ),
              const SizedBox(width: AppSpace.s8),
              Expanded(
                child: Text(
                  'ALPHA · DEBUG · dados reais via BFF',
                  style: AppText.corpo13.copyWith(
                    color: AppColors.marinho,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.s12),
          _Linha('Nome', sessao.login?.nome ?? '—'),
          _Linha('Vínculo', vinculo == null ? '—' : _vinculoTexto(vinculo)),
          _Linha('Matrícula', vinculo?.matricula ?? 'não informada pela API'),
          if (sessao.login?.debugSigws case final bruto?) ...[
            const SizedBox(height: AppSpace.s12),
            Text(
              'Objeto do SIGWS (CPF mascarado)',
              style: AppText.corpo13.copyWith(
                color: AppColors.marinho,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpace.s8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpace.s12),
              decoration: const BoxDecoration(
                color: AppColors.branco,
                borderRadius: AppRadius.ficha,
              ),
              child: SelectableText(
                const JsonEncoder.withIndent('  ').convert(bruto),
                style: AppText.legenda11.copyWith(
                  color: AppColors.tinta,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpace.s12),
          Text(
            'Funções (toque para abrir)',
            style: AppText.corpo13.copyWith(
              color: AppColors.marinho,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpace.s4),
          for (final f in _funcoes) _LinhaFuncao(f),
        ],
      ),
    );
  }

  String _vinculoTexto(Vinculo v) {
    final tipo = switch (v.tipo) {
      TipoVinculo.aluno => 'Discente',
      TipoVinculo.professor => 'Docente',
      TipoVinculo.servidor => 'Servidor',
    };
    return '$tipo · ${v.descricao}';
  }
}

class _Linha extends StatelessWidget {
  const _Linha(this.rotulo, this.valor);

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(
              rotulo,
              style: AppText.corpo13.copyWith(color: AppColors.tinta),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: AppText.corpo13.copyWith(
                color: AppColors.tinta,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LinhaFuncao extends StatelessWidget {
  const _LinhaFuncao(this.funcao);

  final _Funcao funcao;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () =>
          funcao.aba ? context.go(funcao.rota) : context.push(funcao.rota),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpace.alvoToque),
        child: Row(
          children: [
            Icon(funcao.icone, size: 18, color: AppColors.marinho),
            const SizedBox(width: AppSpace.s12),
            Expanded(
              child: Text(
                funcao.nome,
                style: AppText.corpo13.copyWith(color: AppColors.tinta),
              ),
            ),
            const Icon(AppIcons.seta, size: 16, color: AppColors.marinho),
          ],
        ),
      ),
    );
  }
}
