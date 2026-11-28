import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../providers/paineis_kmv_provider.dart';

// Painéis 10, 11 e 12 do Dashboard (KMV-315) — espelham a web.
// Âmbar = pagou acima da ANP; verde = abaixo (economia).

final _moeda2 = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
final _numero = NumberFormat.decimalPattern('pt_BR');

const _verde = Color(0xFF15803D);
const _ambar = Color(0xFFB45309);

String _pct(double v) =>
    '${v > 0 ? '+' : ''}${v.toStringAsFixed(1).replaceAll('.', ',')}%';

String _rotuloMesIso(String iso) {
  final p = iso.split('-');
  const m = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez'
  ];
  return '${m[int.parse(p[1]) - 1]}. de ${p[0].substring(2)}';
}

Widget _titulo(String texto, String subtitulo) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(texto,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(subtitulo,
              style: TextStyle(fontSize: 11, color: AppTheme.grey500)),
        ],
      ),
    );

Widget _cardResumo(String rotulo, String valor, {Color? cor}) => Container(
      width: 150,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.grey200),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
        ],
      ),
    );

Widget _barra(double fracao, Color cor) => ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: fracao.clamp(0.02, 1.0),
        minHeight: 8,
        backgroundColor: AppTheme.grey200,
        valueColor: AlwaysStoppedAnimation(cor),
      ),
    );

/// Painel 10 — Preço pago vs. referência ANP.
class PainelPrecoAnp extends StatelessWidget {
  final PaineisKmvDados dados;
  const PainelPrecoAnp({super.key, required this.dados});

  @override
  Widget build(BuildContext context) {
    final linhas = dados.savingAnp;
    final doMes = linhas.where((l) => l.mes == dados.mesIso).toList();
    final resumo = resumirSaving(doMes);
    final cats = (doMes.map((l) => l.categoria).toSet().toList()
      ..sort((a, b) {
        double lit(String c) => resumirSaving(doMes.where((l) => l.categoria == c))
            .litrosRef;
        return lit(b).compareTo(lit(a));
      }));
    final meses = linhas.map((l) => l.mes).toSet().toList()..sort();

    Color cor(double dif) => dif >= 0 ? _verde : _ambar;
    void abrirDetalhe([String? cat]) {
      final q = {
        'ano': '${dados.ano}',
        'mes': '${dados.mes}',
        if (cat != null) 'cat': cat,
      };
      context.push(Uri(path: '/dashboard/preco-anp', queryParameters: q)
          .toString());
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _titulo(
              '10. Preço pago vs. referência ANP — ${_rotuloMesIso(dados.mesIso)}',
              'Compara o preço de bomba pago com a média ANP da semana do abastecimento (município; se não houver, estado; depois Brasil). Descontos negociados não estão incluídos: o dado recebido traz só o preço de bomba.',
            ),
            if (doMes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Sem abastecimentos com referência ANP no período.',
                    style: TextStyle(color: AppTheme.grey500, fontSize: 12)),
              )
            else ...[
              Wrap(spacing: 8, runSpacing: 8, children: [
                _cardResumo('Pago (bomba)', _moeda2.format(resumo.pago)),
                _cardResumo('Referência ANP', _moeda2.format(resumo.ref)),
                _cardResumo(
                    resumo.diferenca >= 0 ? 'Economia vs. ANP' : 'Acima da ANP',
                    '${_moeda2.format(resumo.diferenca.abs())} (${_pct(resumo.pct)})',
                    cor: cor(resumo.diferenca)),
                _cardResumo('Litros com referência',
                    '${resumo.cobertura.toStringAsFixed(0)}%'),
              ]),
              const SizedBox(height: 12),
              Text('Por combustível (toque para ver o detalhe)',
                  style: TextStyle(fontSize: 11, color: AppTheme.grey600)),
              const SizedBox(height: 4),
              ...cats.map((c) {
                final r = resumirSaving(doMes.where((l) => l.categoria == c));
                return InkWell(
                  onTap: () => abrirDetalhe(c),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Expanded(
                        flex: 5,
                        child: Text(nomeCategoriaAnp[c] ?? c,
                            style: const TextStyle(
                                fontSize: 12,
                                decoration: TextDecoration.underline,
                                decorationStyle: TextDecorationStyle.dotted)),
                      ),
                      Expanded(
                          flex: 3,
                          child: Text(_moeda2.format(r.pago),
                              style: const TextStyle(fontSize: 11))),
                      Expanded(
                          flex: 3,
                          child: Text(_moeda2.format(r.ref),
                              style: const TextStyle(fontSize: 11))),
                      Expanded(
                          flex: 2,
                          child: Text(_pct(r.pct),
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: cor(r.diferenca)))),
                    ]),
                  ),
                );
              }),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => abrirDetalhe(),
                  child: const Text(
                      'Ver detalhe por posto, cidade e abastecimento →',
                      style: TextStyle(fontSize: 12)),
                ),
              ),
              const Divider(),
              Text('Evolução mensal (6 meses)',
                  style: TextStyle(fontSize: 11, color: AppTheme.grey600)),
              const SizedBox(height: 4),
              ...meses.map((m) {
                final r = resumirSaving(linhas.where((l) => l.mes == m));
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Expanded(
                        flex: 3,
                        child: Text(_rotuloMesIso(m),
                            style: const TextStyle(fontSize: 12))),
                    Expanded(
                        flex: 3,
                        child: Text(_moeda2.format(r.pago),
                            style: const TextStyle(fontSize: 11))),
                    Expanded(
                        flex: 3,
                        child: Text(_moeda2.format(r.ref),
                            style: const TextStyle(fontSize: 11))),
                    Expanded(
                        flex: 2,
                        child: Text(_pct(r.pct),
                            textAlign: TextAlign.end,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: cor(r.diferenca)))),
                  ]),
                );
              }),
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                    'Colunas: pago · referência ANP · diferença (verde = abaixo da ANP, âmbar = acima).',
                    style: TextStyle(fontSize: 10, color: AppTheme.grey500)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Painel 11 — Mix de combustíveis (participação dentro da categoria).
class PainelMixCombustiveis extends StatelessWidget {
  final PaineisKmvDados dados;
  const PainelMixCombustiveis({super.key, required this.dados});

  @override
  Widget build(BuildContext context) {
    const grupos = ['Frota pesada', 'Frota leve'];
    final porGrupo = grupos
        .map((g) {
          final itens = dados.mix.where((l) => l.categoria == g).toList()
            ..sort((a, b) => b.litros.compareTo(a.litros));
          final totalL = itens.fold<double>(0, (s, l) => s + l.litros);
          final totalV = itens.fold<double>(0, (s, l) => s + l.valor);
          return (grupo: g, itens: itens, litros: totalL, valor: totalV);
        })
        .where((g) => g.itens.isNotEmpty)
        .toList();
    final segregados = dados.mix
        .where((l) => l.categoria == 'GNV' || l.categoria == 'Aditivo (Arla)')
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _titulo(
              '11. Mix de combustíveis — ${_rotuloMesIso(dados.mesIso)}',
              'Participação de cada produto no volume da sua categoria. Frota pesada (diesel) e frota leve (gasolina e etanol) ficam separadas. GNV e Arla aparecem à parte e não entram nesses totais.',
            ),
            if (porGrupo.isEmpty && segregados.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Sem abastecimentos no período.',
                    style: TextStyle(color: AppTheme.grey500, fontSize: 12)),
              ),
            for (final g in porGrupo) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                child: Text(
                    '${g.grupo} — ${_numero.format(g.litros.round())} L · ${_moeda2.format(g.valor)}',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              for (final i in g.itens)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(i.produto, style: const TextStyle(fontSize: 12)),
                          Text(
                              '${_numero.format(i.litros.round())} L · ${(g.litros > 0 ? i.litros / g.litros * 100 : 0).toStringAsFixed(1).replaceAll('.', ',')}%',
                              style: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      _barra(g.litros > 0 ? i.litros / g.litros : 0,
                          AppTheme.accento),
                    ],
                  ),
                ),
            ],
            if (segregados.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: segregados
                    .map((i) => _cardResumo(
                        '${i.produto} (à parte)',
                        '${_numero.format(i.litros.round())} ${i.produto == 'GNV' ? 'm³' : 'L'} · ${_moeda2.format(i.valor)}'))
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Painel 12 — Não autorizadas por motivo.
class PainelNaoAutorizadas extends StatelessWidget {
  final PaineisKmvDados dados;
  const PainelNaoAutorizadas({super.key, required this.dados});

  @override
  Widget build(BuildContext context) {
    final linhas = dados.naoAutorizadas;
    final total = linhas.fold<int>(0, (s, l) => s + l.qtd);
    final base = linhas.isEmpty ? 0 : linhas.first.totalPeriodo;
    final maximo = linhas.fold<int>(1, (m, l) => l.qtd > m ? l.qtd : m);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _titulo(
              '12. Não autorizadas por motivo — ${_rotuloMesIso(dados.mesIso)}',
              'Tentativas de abastecimento recusadas ou canceladas. Mostra onde a operação trava (código expirado, limite de crédito, veículo fora do raio do posto etc.).',
            ),
            if (linhas.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                    'Nenhuma tentativa recusada ou cancelada no período.',
                    style: TextStyle(color: AppTheme.grey500, fontSize: 12)),
              )
            else ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                    '$total de $base tentativas (${base > 0 ? (total / base * 100).toStringAsFixed(1).replaceAll('.', ',') : '0'}%) não foram autorizadas.',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              for (final l in linhas)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child: Text(l.motivo,
                                  style: const TextStyle(fontSize: 12))),
                          const SizedBox(width: 8),
                          Text(
                              '${l.qtd} · ${l.qtdVeiculos} veíc. · ${l.qtdPostos} posto(s)',
                              style: const TextStyle(
                                  fontSize: 11, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      _barra(l.qtd / maximo,
                          l.tipo == 'cancelada' ? AppTheme.grey400 : _ambar),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
