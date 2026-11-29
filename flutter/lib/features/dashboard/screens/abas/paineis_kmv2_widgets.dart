import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../providers/paineis_kmv2_provider.dart';

// Painéis 13 a 19 do Dashboard (KMV-315) — espelham a web.

final _moeda0 =
    NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$', decimalDigits: 0);
final _moeda3 =
    NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$', decimalDigits: 3);
final _num0 = NumberFormat.decimalPattern('pt_BR');

const _verde = Color(0xFF15803D);
const _ambar = Color(0xFFB45309);

double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;
int _i(dynamic v) => (v as num?)?.toInt() ?? 0;
List<Map<String, dynamic>> _lista(dynamic v) => v is List
    ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
    : <Map<String, dynamic>>[];
String _pct1(double v) => '${v.toStringAsFixed(1).replaceAll('.', ',')}%';

const _meses = [
  'jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'
];
String _rotuloMes(int ano, int mes) => '${_meses[mes - 1]}. de ${ano % 100}';

Widget _cartao(String titulo, String subtitulo, List<Widget> filhos) => Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo,
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(subtitulo,
                style: TextStyle(fontSize: 11, color: AppTheme.grey500)),
            const SizedBox(height: 10),
            ...filhos,
          ],
        ),
      ),
    );

Widget _vazio(String t) => Padding(
      padding: const EdgeInsets.all(8),
      child: Text(t, style: TextStyle(color: AppTheme.grey500, fontSize: 12)),
    );

Widget _resumo(String rotulo, String valor, {Color? cor, String? sub}) =>
    Container(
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
          if (sub != null)
            Text(sub, style: TextStyle(fontSize: 10, color: AppTheme.grey500)),
        ],
      ),
    );

Widget _cards(List<Widget> c) => Wrap(spacing: 8, runSpacing: 8, children: c);

Widget _subtitulo(String t) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(t,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    );

/// Linha "rótulo à esquerda, valores à direita".
Widget _linha(String esq, String dir, {String? sub, Color? corDir}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(esq, style: const TextStyle(fontSize: 12)),
                if (sub != null && sub.isNotEmpty)
                  Text(sub,
                      style: TextStyle(fontSize: 10, color: AppTheme.grey500)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(dir,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: corDir)),
        ],
      ),
    );

String _local(Map<String, dynamic> m) =>
    [m['municipio'], m['uf']].where((e) => e != null && '$e'.isNotEmpty).join('/');

/// 13. Frota ativa
class PainelFrotaAtiva extends StatelessWidget {
  final PaineisKmv2Dados dados;
  const PainelFrotaAtiva({super.key, required this.dados});
  @override
  Widget build(BuildContext context) {
    final f = dados.frotaAtiva;
    return _cartao(
      '13. Frota ativa — ${_rotuloMes(dados.ano, dados.mes)}',
      'Veículos cadastrados que abasteceram no período e os que ficaram parados.',
      f == null
          ? [_vazio('Sem dados no período.')]
          : [
              _cards([
                _resumo('Cadastrados', '${_i(f['cadastrados'])}'),
                _resumo('Ativos', '${_i(f['ativos'])}', cor: _verde),
                _resumo('Fora do cadastro', '${_i(f['fora_cadastro'])}',
                    cor: _i(f['fora_cadastro']) > 0 ? _ambar : null),
                _resumo('Motoristas', '${_i(f['motoristas'])}'),
                _resumo('Postos', '${_i(f['postos'])}'),
                _resumo('Transações', _num0.format(_i(f['transacoes']))),
              ]),
              _subtitulo(
                  'Sem abastecimento no período (${_i(f['sem_abastecimento_total'])})'),
              if (_lista(f['sem_abastecimento']).isEmpty)
                _vazio('Todos os veículos cadastrados abasteceram.')
              else
                ..._lista(f['sem_abastecimento']).map((v) => _linha(
                      '${v['placa']}',
                      v['ultimo'] == null ? 'nunca' : 'últ. ${v['ultimo']}',
                      sub: [v['marca'], v['modelo']]
                          .where((e) => e != null)
                          .join(' '),
                    )),
            ],
    );
  }
}

/// 14. Qualidade do hodômetro
class PainelQualidadeHodometro extends StatelessWidget {
  final PaineisKmv2Dados dados;
  const PainelQualidadeHodometro({super.key, required this.dados});
  @override
  Widget build(BuildContext context) {
    final q = dados.hodometro;
    const rotulos = {
      'origem': 'Por origem do dado',
      'posto': 'Por posto',
      'placa': 'Por veículo',
      'motorista': 'Por motorista',
    };
    final total = _i(q?['total']);
    final sem = _i(q?['sem_hodometro']);
    final pct = total > 0 ? sem / total * 100 : 0.0;
    final itens = _lista(q?['itens']);
    return _cartao(
      '14. Qualidade do hodômetro — ${_rotuloMes(dados.ano, dados.mes)}',
      'Abastecimentos sem hodômetro informado: sem ele não há km/L confiável.',
      q == null || total == 0
          ? [_vazio('Sem abastecimentos no período.')]
          : [
              _cards([
                _resumo('Sem hodômetro', _pct1(pct),
                    cor: pct > 10 ? _ambar : _verde, sub: '$sem de $total'),
              ]),
              for (final dim in rotulos.keys) ...[
                if (itens.any((e) => e['dim'] == dim)) ...[
                  _subtitulo(rotulos[dim]!),
                  ...itens.where((e) => e['dim'] == dim).map((e) {
                    final t = _i(e['total']);
                    final s = _i(e['sem']);
                    return _linha('${e['chave']}',
                        '${_pct1(t > 0 ? s / t * 100 : 0)} · $s/$t');
                  }),
                ],
              ],
            ],
    );
  }
}

/// 15. Desvios de abastecimento
class PainelDesvios extends StatelessWidget {
  final PaineisKmv2Dados dados;
  const PainelDesvios({super.key, required this.dados});
  @override
  Widget build(BuildContext context) {
    final d = dados.desvios;
    const titulos = {
      'acima_tanque': 'Litros acima da capacidade do tanque',
      'consumo_abaixo': 'Consumo muito abaixo do esperado',
      'consumo_acima': 'Consumo acima do possível',
    };
    final itens = _lista(d?['itens']);
    final resumo = (d?['resumo'] as Map?) ?? const {};
    return _cartao(
      '15. Desvios de abastecimento — ${_rotuloMes(dados.ano, dados.mes)}',
      'Abastecimento maior que o tanque, ou km/L fora de 50%–180% da autonomia cadastrada.',
      d == null
          ? [_vazio('Sem dados no período.')]
          : [
              _cards([
                _resumo('Avaliados', _num0.format(_i(d['avaliados']))),
                _resumo('Sem tanque cadastrado',
                    _num0.format(_i(d['sem_cadastro_tanque']))),
                _resumo('Litros acima do tanque',
                    '${_num0.format(_d(d['litros_acima_tanque']))} L',
                    cor: _d(d['litros_acima_tanque']) > 0 ? _ambar : null),
              ]),
              for (final t in titulos.keys) ...[
                _subtitulo('${titulos[t]} (${_i(resumo[t])})'),
                if (!itens.any((e) => e['tipo'] == t))
                  _vazio('Nenhum caso no período.')
                else
                  ...itens.where((e) => e['tipo'] == t).map((e) {
                    final km = e['km_l'] == null
                        ? ''
                        : ' · ${_d(e['km_l']).toStringAsFixed(1).replaceAll('.', ',')} km/L';
                    return _linha(
                      '${e['placa']} · ${_num0.format(_d(e['litros']))} L$km',
                      '${e['dia']}',
                      sub: [e['motorista'], e['posto']]
                          .where((x) => x != null)
                          .join(' · '),
                    );
                  }),
              ],
            ],
    );
  }
}

/// 16. Rankings
class PainelRankings extends StatelessWidget {
  final PaineisKmv2Dados dados;
  const PainelRankings({super.key, required this.dados});

  List<Widget> _postos(String titulo, dynamic itens) {
    final l = _lista(itens);
    return [
      _subtitulo(titulo),
      if (l.isEmpty)
        _vazio('Sem postos na amostra mínima.')
      else
        ...l.map((p) {
          final idx = _d(p['indice']);
          return _linha(
            ('${p['nome'] ?? 'Posto não informado'}').trim(),
            '${_moeda0.format(_d(p['gasto']))} · ${idx.toStringAsFixed(1).replaceAll('.', ',')}',
            sub: _local(p),
            corDir: idx > 100 ? _ambar : _verde,
          );
        }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final r = dados.rankings;
    final veic = _lista(r?['veiculos_menor_gasto']);
    final mot = _lista(r?['motoristas_menor_gasto']);
    return _cartao(
      '16. Rankings: promotores e postos — ${_rotuloMes(dados.ano, dados.mes)}',
      'Menores gastos (mín. 3 abastecimentos) e postos por gasto e preço. Índice: 100 = média da frota; abaixo = pagou menos.',
      r == null
          ? [_vazio('Sem dados no período.')]
          : [
              _subtitulo('Veículos de menor gasto'),
              if (veic.isEmpty)
                _vazio('Sem veículos com 3 ou mais abastecimentos.')
              else
                ...veic.map((v) => _linha('${v['placa']}',
                    '${_moeda0.format(_d(v['gasto']))} · ${_i(v['qtd'])}x',
                    sub: '${v['marca'] ?? ''}')),
              _subtitulo('Motoristas de menor gasto'),
              if (mot.isEmpty)
                _vazio('Sem motoristas com 3 ou mais abastecimentos.')
              else
                ...mot.map((m) => _linha('${m['nome']}',
                    '${_moeda0.format(_d(m['gasto']))} · ${_i(m['qtd'])}x')),
              ..._postos('Postos com maior gasto', r['postos_maior_gasto']),
              ..._postos('Postos mais baratos (índice)', r['postos_menor_preco']),
              ..._postos('Postos mais caros (índice)', r['postos_maior_preco']),
            ],
    );
  }
}

/// 17. Gasto, volume e projeção
class PainelGastoProjecao extends StatelessWidget {
  final PaineisKmv2Dados dados;
  const PainelGastoProjecao({super.key, required this.dados});
  @override
  Widget build(BuildContext context) {
    final g = dados.gastoProj;
    const dow = ['Dom', 'Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb'];
    Widget bloco() {
      final gasto = _d(g!['gasto_atual']);
      final litros = _d(g['litros_atual']);
      final anterior = _d(g['gasto_mesmo_periodo_anterior']);
      final variacao = anterior > 0 ? (gasto - anterior) / anterior * 100 : null;
      final projetar = g['projetar'] == true && g['gasto_projetado'] != null;
      final dias = _lista(g['por_dia_semana']);
      final medias =
          dias.map((e) => _d(e['gasto']) / (_i(e['dias']) > 0 ? _i(e['dias']) : 1));
      final maxMedia = medias.fold<double>(1, (a, b) => b > a ? b : a);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cards([
            _resumo('Gasto até o dia ${_i(g['dia_atual'])}', _moeda0.format(gasto),
                sub: variacao == null
                    ? null
                    : '${variacao > 0 ? '+' : ''}${_pct1(variacao)} vs. mês anterior',
                cor: null),
            _resumo('Volume', '${_num0.format(litros)} L',
                sub: litros > 0 ? '${_moeda3.format(gasto / litros)}/L' : null),
            _resumo(
                projetar
                    ? 'Projeção (${_i(g['dias_no_mes'])} dias)'
                    : 'Total do mês',
                _moeda0.format(projetar ? _d(g['gasto_projetado']) : gasto)),
            _resumo('Mês anterior', _moeda0.format(_d(g['gasto_mes_anterior'])),
                sub: '${_num0.format(_d(g['litros_mes_anterior']))} L'),
          ]),
          _subtitulo('Média de gasto por dia da semana'),
          for (final e in dias)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                SizedBox(
                    width: 34,
                    child: Text(dow[_i(e['dow']) % 7],
                        style: TextStyle(fontSize: 11, color: AppTheme.grey500))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: ((_d(e['gasto']) /
                                  (_i(e['dias']) > 0 ? _i(e['dias']) : 1)) /
                              maxMedia)
                          .clamp(0.02, 1.0),
                      minHeight: 8,
                      backgroundColor: AppTheme.grey200,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                    width: 70,
                    child: Text(
                        _moeda0.format(_d(e['gasto']) /
                            (_i(e['dias']) > 0 ? _i(e['dias']) : 1)),
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 11))),
              ]),
            ),
          _subtitulo('Por UF'),
          ..._lista(g['por_uf']).map((u) => _linha('${u['uf']}',
              _moeda0.format(_d(u['gasto'])),
              sub: '${_num0.format(_d(u['litros']))} L')),
          _subtitulo('Por tipo de veículo'),
          ..._lista(g['por_tipo_veiculo']).map((t) => _linha('${t['tipo']}',
              _moeda0.format(_d(t['gasto'])),
              sub: '${_num0.format(_d(t['litros']))} L')),
        ],
      );
    }

    return _cartao(
      '17. Gasto, volume e projeção — ${_rotuloMes(dados.ano, dados.mes)}',
      'Projeção = gasto até hoje + média de cada dia da semana (últimos 90 dias) nos dias que faltam. Estimativa, sem mudança de preço.',
      g == null ? [_vazio('Sem dados no período.')] : [bloco()],
    );
  }
}

/// 18. Recolha de nota fiscal
class PainelNfPendente extends StatelessWidget {
  final PaineisKmv2Dados dados;
  const PainelNfPendente({super.key, required this.dados});
  @override
  Widget build(BuildContext context) {
    final n = dados.nfPendente;
    final total = _i(n?['total']);
    final com = _i(n?['com_nota']);
    final pct = total > 0 ? com / total * 100 : 0.0;
    return _cartao(
      '18. Recolha de nota fiscal — ${_rotuloMes(dados.ano, dados.mes)}',
      'Abastecimentos autorizados com e sem nota fiscal. Meta de referência: 80–90%.',
      n == null || total == 0
          ? [_vazio('Sem abastecimentos no período.')]
          : [
              _cards([
                _resumo('Recolha', _pct1(pct),
                    cor: pct < 80 ? _ambar : _verde, sub: '$com de $total'),
                _resumo('Sem nota', '${_i(n['sem_nota'])}'),
                _resumo('Valor sem nota', _moeda0.format(_d(n['valor_sem_nota'])),
                    cor: _ambar,
                    sub: 'de ${_moeda0.format(_d(n['valor_total']))}'),
              ]),
              _subtitulo('Postos com maior valor sem nota'),
              ..._lista(n['por_posto']).map((p) => _linha(
                  ('${p['posto']}').trim(), _moeda0.format(_d(p['valor_sem'])),
                  sub: '${_i(p['sem'])}/${_i(p['total'])} sem nota')),
            ],
    );
  }
}

/// 19. Posto negociado vs. não negociado
class PainelNegociado extends StatelessWidget {
  final PaineisKmv2Dados dados;
  const PainelNegociado({super.key, required this.dados});
  @override
  Widget build(BuildContext context) {
    final n = dados.negociado;
    final itens = _lista(n?['itens']);
    return _cartao(
      '19. Posto negociado vs. não negociado — ${_rotuloMes(dados.ano, dados.mes)}',
      'Abastecimento fora da rede negociada em cidades onde já há posto negociado, e a economia potencial.',
      n == null || _i(n['postos_negociados']) == 0
          ? [_vazio('Nenhum posto com negociação aceita cadastrado.')]
          : [
              _cards([
                _resumo('Na rede negociada', _moeda0.format(_d(n['valor_dentro'])),
                    sub:
                        '${_num0.format(_d(n['litros_dentro']))} L · ${_i(n['postos_negociados'])} posto(s)'),
                _resumo('Fora da rede', _moeda0.format(_d(n['valor_fora'])),
                    sub: '${_num0.format(_d(n['litros_fora']))} L'),
                _resumo('Fora, com alternativa',
                    _moeda0.format(_d(n['fora_com_alternativa_valor'])),
                    cor: _ambar,
                    sub:
                        '${_num0.format(_d(n['fora_com_alternativa_litros']))} L'),
                _resumo('Economia potencial',
                    _moeda0.format(_d(n['economia_potencial'])),
                    cor: _verde),
              ]),
              _subtitulo('Postos fora da rede'),
              if (itens.isEmpty)
                _vazio('Nenhum abastecimento fora da rede em cidades com posto negociado.')
              else
                ...itens.map((i) => _linha(('${i['posto']}').trim(),
                    _moeda0.format(_d(i['economia'])),
                    sub:
                        '${_local(i)} · ${_num0.format(_d(i['litros']))} L · ${_moeda0.format(_d(i['valor']))}',
                    corDir: _verde)),
            ],
    );
  }
}
