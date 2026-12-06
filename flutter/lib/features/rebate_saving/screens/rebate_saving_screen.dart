import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/sessao_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/rebate_saving_provider.dart';

final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
final _numero = NumberFormat.decimalPattern('pt_BR');
final _dataBr = DateFormat('dd/MM/yyyy');
const _meses = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];

String _br(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : _dataBr.format(d);
}

String _litros(double? v) => v == null ? '—' : '${NumberFormat('#,##0', 'pt_BR').format(v)} L';
String _reais(double? v) => v == null ? '—' : _moeda.format(v);

String _rotuloMes(String chave) {
  final d = DateTime.tryParse('$chave-01');
  return d == null ? chave : '${_meses[d.month - 1]}/${d.year.toString().substring(2)}';
}

const _rotuloPeriodo = {'ciclo': 'Ciclo atual', 'mensal': 'Mês', 'trimestral': 'Trimestre', 'anual': 'Ano'};
const _rotuloStatus = {'previsto': 'Previsto', 'apurado': 'Apurado', 'aplicado_boleto': 'Aplicado no boleto'};

// Etapa 2D (06/12/2026) — porta da tela web /rebate. Ver regras e fonte dos
// números em rebate_saving_provider.dart.
class RebateSavingScreen extends ConsumerStatefulWidget {
  const RebateSavingScreen({super.key});

  @override
  ConsumerState<RebateSavingScreen> createState() => _RebateSavingScreenState();
}

class _RebateSavingScreenState extends ConsumerState<RebateSavingScreen> {
  int _meses = 6;
  String _dataBase = 'transacao';

  @override
  Widget build(BuildContext context) {
    final sessao = ref.watch(sessaoProvider).valueOrNull;
    final podeVer = sessao != null && (sessao.ehAdmin || sessao.perfil == 'gestor_frota');
    final filtro = (meses: _meses, dataBase: _dataBase);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.glassNavGradient)),
        foregroundColor: AppTheme.glassTexto,
        iconTheme: IconThemeData(color: AppTheme.glassIcone),
        title: const Text('Rebate e Saving'),
      ),
      body: !podeVer
          ? _aviso('O rebate e o Saving na veia ficam visíveis só para o gestor da frota.')
          : RefreshIndicator(
              onRefresh: () async => ref.invalidate(rebateSavingProvider),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Quanto falta para bater as metas do contrato e quanto você economiza em relação ao preço de bomba.',
                    style: TextStyle(fontSize: 12, color: AppTheme.grey500),
                  ),
                  const SizedBox(height: 12),
                  _filtros(),
                  const SizedBox(height: 16),
                  ref.watch(rebateSavingProvider(filtro)).when(
                        data: _corpo,
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (e, _) => _aviso('Não foi possível carregar agora. Puxe para atualizar.\n$e', erro: true),
                      ),
                ],
              ),
            ),
    );
  }

  Widget _filtros() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final m in const [3, 6, 12])
          ChoiceChip(
            label: Text('$m meses'),
            selected: _meses == m,
            onSelected: (_) => setState(() => _meses = m),
          ),
        ChoiceChip(
          label: const Text('Data do abastecimento'),
          selected: _dataBase == 'transacao',
          onSelected: (_) => setState(() => _dataBase = 'transacao'),
        ),
        ChoiceChip(
          label: const Text('Data de faturamento'),
          selected: _dataBase == 'faturamento',
          onSelected: (_) => setState(() => _dataBase = 'faturamento'),
        ),
      ],
    );
  }

  Widget _corpo(RebateSavingDados d) {
    if (d.empresaId == null) return _aviso('Selecione um cliente para ver o rebate e o saving.');
    final contratos = d.porContrato;
    final nomes = {for (final t in d.termometro) t.contratoId: t.contratoNome};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _secao('Termômetro do rebate', 'Posição em ${_br(d.hoje)}. O estimado segue a regra do contrato; o oficial aparece quando a FNI fecha o ciclo.'),
        if (contratos.isEmpty)
          _aviso('Nenhum contrato de rebate ativo para este cliente. Fale com o time FNI para cadastrar.')
        else
          for (final e in contratos.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 6),
              child: Text(e.value.first.contratoNome, style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.grey800)),
            ),
            for (final t in e.value) _cartaoTermometro(t),
          ],
        if (d.apuracoes.isNotEmpty) ...[
          const SizedBox(height: 16),
          _secao('Histórico de apurações', null),
          for (final a in d.apuracoes) _linhaApuracao(a, nomes[a.contratoId] ?? '—'),
        ],
        const SizedBox(height: 16),
        _secaoSaving(d),
      ],
    );
  }

  Widget _cartaoTermometro(LinhaTermometro t) {
    final situacao = situacaoTermometro(t.pctMeta, t.projecao, t.meta);
    final cor = switch (situacao.tom) {
      TomTermometro.ok => AppTheme.fgOk,
      TomTermometro.atencao => AppTheme.fgAviso,
      TomTermometro.risco => AppTheme.fgErro,
      TomTermometro.neutro => AppTheme.grey500,
    };
    final fmt = t.emLitros ? _litros : _reais;
    final pct = (t.pctMeta ?? 0).clamp(0, 100) / 100;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text((_rotuloPeriodo[t.periodicidade] ?? t.periodicidade).toUpperCase(),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.grey500)),
              const Spacer(),
              Text('${_br(t.periodoInicio)} a ${_br(t.periodoFim)}', style: TextStyle(fontSize: 11, color: AppTheme.grey500)),
            ]),
            const SizedBox(height: 6),
            Text(fmt(t.realizado), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.grey900)),
            Text(t.meta != null ? 'de ${fmt(t.meta)} de meta' : 'sem meta para este período',
                style: TextStyle(fontSize: 12, color: AppTheme.grey500)),
            if (t.meta != null) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: pct.toDouble(), minHeight: 8, color: cor, backgroundColor: AppTheme.grey200),
              ),
              const SizedBox(height: 4),
              Row(children: [
                Text(situacao.rotulo, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: cor)),
                const Spacer(),
                Text('${_numero.format(double.parse((t.pctMeta ?? 0).toStringAsFixed(1)))}%',
                    style: TextStyle(fontSize: 12, color: AppTheme.grey500)),
              ]),
            ],
            const SizedBox(height: 8),
            if (t.meta != null) ...[
              _par('Falta', fmt(math.max(0, t.falta ?? 0))),
              _par('Projeção no fim', fmt(t.projecao)),
            ],
            _par('Dias restantes', t.diasRestantes?.toString() ?? '—'),
            _par('Rebate estimado', _reais(t.rebateEstimado), destaque: true),
          ],
        ),
      ),
    );
  }

  Widget _linhaApuracao(Apuracao a, String contrato) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text('$contrato · ${_br(a.cicloInicio)} a ${_br(a.cicloFim)}', style: const TextStyle(fontSize: 13)),
      subtitle: Text('${_litros(a.volume)} · estimado ${_reais(a.rebateCalculado)} · ${_rotuloStatus[a.status] ?? a.status}',
          style: TextStyle(fontSize: 12, color: AppTheme.grey500)),
      trailing: Text(_reais(a.rebateOficial), style: const TextStyle(fontWeight: FontWeight.w600)),
    );
  }

  Widget _secaoSaving(RebateSavingDados d) {
    final totais = agruparSaving(d.saving, (_) => 'total');
    final porMes = agruparSaving(d.saving, (l) => l.mes.substring(0, 7))..sort((a, b) => a.chave.compareTo(b.chave));
    final porProduto = agruparSaving(d.saving, (l) => l.categoria)..sort((a, b) => b.saving.compareTo(a.saving));
    final total = totais.isEmpty ? null : totais.first;
    final maior = porMes.isEmpty ? 1.0 : porMes.map((m) => m.saving.abs()).reduce(math.max).clamp(1, double.infinity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _secao(
          'Saving na veia',
          'Preço de bomba do posto (da sua planilha de preços, válido no dia de cada abastecimento) contra o preço negociado que você pagou, '
              'de ${_br(d.inicioSaving)} a ${_br(d.hoje)}, pela ${_dataBase == 'faturamento' ? 'data de faturamento' : 'data do abastecimento'}.',
        ),
        if (total == null)
          _aviso('Nenhum abastecimento no período.')
        else ...[
          Wrap(spacing: 8, runSpacing: 8, children: [
            _indicador('Saving no período', _reais(total.saving),
                total.pctSaving == null ? '—' : '${_numero.format(double.parse(total.pctSaving!.toStringAsFixed(1)))}% abaixo da bomba',
                cor: total.saving >= 0 ? AppTheme.fgOk : AppTheme.fgErro, fundo: AppTheme.tintOk),
            _indicador('Economia por litro', _reais(total.savingPorLitro), 'nos litros com preço de bomba'),
            _indicador('Litros no período', _litros(total.litros), '${_numero.format(total.qtdAbastecimentos)} abastecimentos'),
            _indicador('Litros com preço de bomba', '${total.pctCobertura.toStringAsFixed(0)}%', 'postos com preço na sua planilha'),
          ]),
          if (total.pctCobertura < 90 && d.postosSemPreco.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _aviso(
                '${(100 - total.pctCobertura).toStringAsFixed(0)}% dos litros não entram no saving porque estes postos não têm preço de bomba '
                'na sua planilha de preços:\n'
                '${d.postosSemPreco.map((p) => '• ${p.nome.isEmpty ? 'Posto sem nome' : p.nome}'
                    '${p.cnpj.isEmpty ? ' (sem CNPJ no abastecimento)' : ' (CNPJ ${p.cnpj})'} — ${_litros(p.litros)}'
                    '${p.temPrecoEmOutraData ? ' · a planilha só tem preço deste posto em datas posteriores' : ''}').join('\n')}\n'
                'Para incluí-los, adicione o preço de bomba desses postos na planilha (na web, em Postos › Importar preços). '
                'O histórico que você já carregou continua valendo para os demais postos, inclusive em meses anteriores.',
                alerta: true,
              ),
            ),
          const SizedBox(height: 16),
          Text('Por mês', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.grey800)),
          const SizedBox(height: 6),
          for (final m in porMes)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                SizedBox(width: 52, child: Text(_rotuloMes(m.chave), style: TextStyle(fontSize: 12, color: AppTheme.grey500))),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (m.saving.abs() / maior).toDouble(),
                      minHeight: 10,
                      color: m.saving >= 0 ? AppTheme.fgOk : AppTheme.fgErro,
                      backgroundColor: AppTheme.grey200,
                    ),
                  ),
                ),
                SizedBox(
                  width: 104,
                  child: Text(_reais(m.saving),
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: m.saving >= 0 ? null : AppTheme.fgErro)),
                ),
              ]),
            ),
          const SizedBox(height: 16),
          Text('Por produto', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.grey800)),
          for (final p in porProduto)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(p.chave, style: const TextStyle(fontSize: 13)),
              subtitle: Text('${_litros(p.litros)} · ${p.savingPorLitro == null ? '—' : '${_reais(p.savingPorLitro)}/L'}',
                  style: TextStyle(fontSize: 12, color: AppTheme.grey500)),
              trailing: Text(_reais(p.saving),
                  style: TextStyle(fontWeight: FontWeight.w600, color: p.saving >= 0 ? null : AppTheme.fgErro)),
            ),
          if (_dataBase == 'faturamento')
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Na visão por faturamento, cada abastecimento entra no mês do vencimento: o da fatura real, quando existe, '
                'ou o estimado pelo ciclo de faturamento e prazo de vencimento do cliente.',
                style: TextStyle(fontSize: 11, color: AppTheme.grey500),
              ),
            ),
        ],
      ],
    );
  }

  Widget _secao(String titulo, String? descricao) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.grey900)),
          if (descricao != null) ...[
            const SizedBox(height: 2),
            Text(descricao, style: TextStyle(fontSize: 12, color: AppTheme.grey500)),
          ],
        ]),
      );

  Widget _par(String rotulo, String valor, {bool destaque = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Row(children: [
          Text(rotulo, style: TextStyle(fontSize: 12, color: AppTheme.grey500)),
          const Spacer(),
          Text(valor,
              style: TextStyle(
                  fontSize: 12, fontWeight: destaque ? FontWeight.w700 : FontWeight.w500, color: destaque ? AppTheme.fgOk : AppTheme.grey800)),
        ]),
      );

  Widget _indicador(String rotulo, String valor, String sub, {Color? cor, Color? fundo}) => Container(
        width: 165,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fundo ?? AppTheme.superficieAlt,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(rotulo, style: TextStyle(fontSize: 11, color: AppTheme.grey600)),
          const SizedBox(height: 4),
          Text(valor, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: cor ?? AppTheme.grey900)),
          Text(sub, style: TextStyle(fontSize: 11, color: AppTheme.grey500)),
        ]),
      );

  Widget _aviso(String texto, {bool erro = false, bool alerta = false}) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: erro ? AppTheme.tintErro : (alerta ? AppTheme.tintAviso : AppTheme.superficieAlt),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(texto,
            style: TextStyle(fontSize: 12, color: erro ? AppTheme.fgErro : (alerta ? AppTheme.fgAviso : AppTheme.grey700))),
      );
}
