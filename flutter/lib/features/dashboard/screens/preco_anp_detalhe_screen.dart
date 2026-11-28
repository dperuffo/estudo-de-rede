import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/indicadores_avancados_provider.dart' show rotuloMesAno;
import '../providers/paineis_kmv_provider.dart';

// Drill down do painel 10 (Preço pago vs. ANP) — espelha
// src/app/(dashboard)/dashboard/preco-anp/page.tsx da web: por posto,
// município, semana, maiores desvios e "posto melhor na mesma cidade".
// Âmbar = pagou acima da ANP; verde = abaixo.

final _moeda2 = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
final _moeda3 =
    NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$', decimalDigits: 3);
final _numero = NumberFormat.decimalPattern('pt_BR');

const _verde = Color(0xFF15803D);
const _ambar = Color(0xFFB45309);

String _pct(double v) =>
    '${v > 0 ? '+' : ''}${v.toStringAsFixed(1).replaceAll('.', ',')}%';
Color _cor(double impacto) => impacto > 0 ? _ambar : _verde;
String _dataBr(String iso) => iso.split('-').reversed.join('/');

class PrecoAnpDetalheScreen extends ConsumerWidget {
  final int ano;
  final int mes;
  final String? categoria;
  const PrecoAnpDetalheScreen(
      {super.key, required this.ano, required this.mes, this.categoria});

  void _filtrar(BuildContext context, String? cat) {
    final q = {'ano': '$ano', 'mes': '$mes', if (cat != null) 'cat': cat};
    context.go(
        Uri(path: '/dashboard/preco-anp', queryParameters: q).toString());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(precoAnpDetalheProvider((ano: ano, mes: mes)));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace:
            Container(decoration: BoxDecoration(gradient: AppTheme.glassNavGradient)),
        foregroundColor: AppTheme.glassTexto,
        iconTheme: IconThemeData(color: AppTheme.glassIcone),
        title: const Text('Preço vs. ANP — detalhe'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/dashboard'),
        ),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Não deu pra carregar o detalhe.\n$e',
                    textAlign: TextAlign.center))),
        data: (todos) {
          final cats = todos.map((r) => r.categoria).toSet().toList()..sort();
          final regs = categoria == null
              ? todos
              : todos.where((r) => r.categoria == categoria).toList();
          final resumo = resumirAnp(regs);
          final sugestoes = sugerirPostosMelhoresAnp(regs).take(10).toList();
          final economia = sugestoes.fold<double>(0, (s, x) => s + x.economia);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Text(rotuloMesAno(ano, mes),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: [
                ChoiceChip(
                    label: const Text('Todos', style: TextStyle(fontSize: 12)),
                    selected: categoria == null,
                    onSelected: (_) => _filtrar(context, null)),
                ...cats.map((c) => ChoiceChip(
                    label: Text(nomeCategoriaAnp[c] ?? c,
                        style: const TextStyle(fontSize: 12)),
                    selected: categoria == c,
                    onSelected: (_) => _filtrar(context, c))),
              ]),
              const SizedBox(height: 12),
              if (regs.isEmpty)
                Card(
                    child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(
                            child: Text(
                                'Sem abastecimentos com referência ANP neste período.',
                                style: TextStyle(color: AppTheme.grey500)))))
              else ...[
                Wrap(spacing: 8, runSpacing: 8, children: [
                  _caixa('Pago (bomba)', _moeda2.format(resumo.pago)),
                  _caixa('Referência ANP', _moeda2.format(resumo.ref)),
                  _caixa(
                      resumo.impacto > 0 ? 'Acima da ANP' : 'Abaixo da ANP',
                      '${_moeda2.format(resumo.impacto.abs())} (${_pct(resumo.pct)})',
                      cor: _cor(resumo.impacto)),
                  _caixa('Economia potencial (mesma cidade)',
                      _moeda2.format(economia)),
                ]),
                const SizedBox(height: 16),
                if (sugestoes.isNotEmpty) _blocoSugestoes(sugestoes),
                _blocoAgregado('Por posto (maior custo acima da ANP primeiro)',
                    agruparPorPostoAnp(regs).take(25).toList()),
                _blocoAgregado('Por município',
                    agruparPorMunicipioAnp(regs).take(15).toList()),
                _blocoAgregado(
                    'Por semana',
                    agruparPorSemanaAnp(regs)
                        .map((l) => LinhaAgregadaAnp(
                            chave: l.chave,
                            rotulo: 'Semana de ${_dataBr(l.chave)}',
                            sub: null,
                            litros: l.litros,
                            pago: l.pago,
                            ref: l.ref,
                            qtd: l.qtd,
                            refMunicipio: l.refMunicipio))
                        .toList()),
                _blocoDesvios(maioresDesviosAnp(regs)),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                      '* Parte da comparação usa a média ANP do estado ou do Brasil, porque não há levantamento do município na semana. Descontos negociados não estão incluídos: o dado recebido traz só o preço de bomba.',
                      style: TextStyle(fontSize: 10, color: AppTheme.grey500)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _caixa(String rotulo, String valor, {Color? cor}) => Container(
        width: 160,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            border: Border.all(color: AppTheme.grey200),
            borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rotulo.toUpperCase(),
              style: TextStyle(
                  fontSize: 9.5,
                  letterSpacing: .4,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.grey500)),
          const SizedBox(height: 4),
          Text(valor,
              style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, color: cor)),
        ]),
      );

  Widget _cartao(String titulo, List<Widget> filhos, {String? subtitulo}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(titulo,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700)),
              if (subtitulo != null)
                Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(subtitulo,
                        style:
                            TextStyle(fontSize: 11, color: AppTheme.grey500))),
              const SizedBox(height: 8),
              ...filhos,
            ]),
          ),
        ),
      );

  Widget _blocoSugestoes(List<SugestaoPostoAnp> lista) => _cartao(
        'Onde agir: posto melhor na mesma cidade',
        lista
            .map((s) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${s.postoAtual} · ${s.municipio}',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                        Text(
                            '${_numero.format(s.litros.round())} L a ${_moeda3.format(s.precoAtual)}/L → ${s.melhorPosto} a ${_moeda3.format(s.melhorPreco)}/L',
                            style: TextStyle(
                                fontSize: 11, color: AppTheme.grey600)),
                        Text('Economia estimada ${_moeda2.format(s.economia)}',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _verde)),
                      ]),
                ))
            .toList(),
        subtitulo:
            'Compara postos que a sua frota já usou, no mesmo município e combustível, e estima a economia se o volume fosse para o mais barato (só postos com pelo menos 100 L). É uma estimativa: confira bandeira, localização e rota antes de redirecionar.',
      );

  Widget _blocoAgregado(String titulo, List<LinhaAgregadaAnp> linhas) =>
      _cartao(
        titulo,
        linhas.isEmpty
            ? [
                Text('Sem dados no período.',
                    style: TextStyle(color: AppTheme.grey500, fontSize: 12))
              ]
            : linhas
                .map((l) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        '${l.rotulo}${l.refMunicipio < l.qtd ? ' *' : ''}',
                                        style: const TextStyle(fontSize: 12)),
                                    Text(
                                        '${l.sub != null ? '${l.sub} · ' : ''}${_numero.format(l.litros.round())} L · ${_moeda3.format(l.precoPago)} vs ${_moeda3.format(l.precoRef)}',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: AppTheme.grey500)),
                                  ]),
                            ),
                            Expanded(
                              flex: 3,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(_moeda2.format(l.impacto),
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: _cor(l.impacto))),
                                    Text(_pct(l.pct),
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: _cor(l.impacto))),
                                  ]),
                            ),
                          ]),
                    ))
                .toList(),
      );

  Widget _blocoDesvios(List<RegistroAnp> lista) => _cartao(
        'Maiores desvios, abastecimento a abastecimento',
        lista.isEmpty
            ? [
                Text('Nenhum abastecimento acima da ANP.',
                    style: TextStyle(color: AppTheme.grey500, fontSize: 12))
              ]
            : lista
                .map((d) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        '${_dataBr(d.data)} · ${d.placa ?? '—'} · ${d.motorista ?? '—'}',
                                        style: const TextStyle(fontSize: 12)),
                                    Text(
                                        '${d.postoNome ?? '—'} · ${d.produto ?? '—'} · ${_numero.format(d.litros.round())} L · ${_moeda3.format(d.precoPago)} vs ${_moeda3.format(d.ref)}',
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: AppTheme.grey500)),
                                  ]),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(_moeda2.format(d.impacto),
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _ambar)),
                            ),
                          ]),
                    ))
                .toList(),
        subtitulo:
            'Os 20 que mais custaram acima da referência. Use para conferir com o motorista ou o posto.',
      );
}
