import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/services/sessao_provider.dart';
import '../../../core/services/supabase_service.dart';

// Etapa 2D (06/12/2026) — porta da tela web /rebate ("Rebate e Saving").
// Usa as MESMAS funções do banco da web, da API e do Assistente
// (cliente_rebate_termometro e cliente_saving_veia), então os números batem
// entre todos os canais. As funções aplicam a regra de acesso no banco:
// rebate só aparece para gestor da frota e admin FNI.
//
// Preço de bomba = planilha de preços dos postos que o PRÓPRIO CLIENTE carrega
// (Postos > Importar preços, na web), válido na data de cada abastecimento.
// Preço pago = o negociado com o posto.

double _d(dynamic v) => v is num ? v.toDouble() : double.tryParse('$v') ?? 0;
double? _dn(dynamic v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));

class LinhaTermometro {
  final String contratoId, contratoNome, periodicidade, periodoInicio, periodoFim;
  final double volume, valor;
  final double? metaVolume, metaValor, faltaVolume, faltaValor, pctMeta;
  final double? projecaoVolume, projecaoValor, rebateEstimado;
  final int? diasRestantes;

  const LinhaTermometro({
    required this.contratoId,
    required this.contratoNome,
    required this.periodicidade,
    required this.periodoInicio,
    required this.periodoFim,
    required this.volume,
    required this.valor,
    this.metaVolume,
    this.metaValor,
    this.faltaVolume,
    this.faltaValor,
    this.pctMeta,
    this.projecaoVolume,
    this.projecaoValor,
    this.rebateEstimado,
    this.diasRestantes,
  });

  factory LinhaTermometro.fromMap(Map<String, dynamic> m) => LinhaTermometro(
        contratoId: '${m['contrato_id']}',
        contratoNome: '${m['contrato_nome'] ?? ''}',
        periodicidade: '${m['periodicidade'] ?? ''}',
        periodoInicio: '${m['periodo_inicio'] ?? ''}',
        periodoFim: '${m['periodo_fim'] ?? ''}',
        volume: _d(m['volume']),
        valor: _d(m['valor']),
        metaVolume: _dn(m['meta_volume']),
        metaValor: _dn(m['meta_valor']),
        faltaVolume: _dn(m['falta_volume']),
        faltaValor: _dn(m['falta_valor']),
        pctMeta: _dn(m['pct_meta']),
        projecaoVolume: _dn(m['projecao_volume']),
        projecaoValor: _dn(m['projecao_valor']),
        rebateEstimado: _dn(m['rebate_estimado']),
        diasRestantes: (m['dias_restantes'] as num?)?.toInt(),
      );

  // Meta em litros tem preferência (como na web); sem ela, usa a meta em R$.
  bool get emLitros => metaVolume != null || metaValor == null;
  double? get meta => emLitros ? metaVolume : metaValor;
  double get realizado => emLitros ? volume : valor;
  double? get falta => emLitros ? faltaVolume : faltaValor;
  double? get projecao => emLitros ? projecaoVolume : projecaoValor;
}

class Apuracao {
  final String contratoId, cicloInicio, cicloFim, status;
  final double volume, rebateCalculado;
  final double? rebateOficial;
  const Apuracao({
    required this.contratoId,
    required this.cicloInicio,
    required this.cicloFim,
    required this.status,
    required this.volume,
    required this.rebateCalculado,
    this.rebateOficial,
  });
  factory Apuracao.fromMap(Map<String, dynamic> m) => Apuracao(
        contratoId: '${m['contrato_id']}',
        cicloInicio: '${m['ciclo_inicio']}',
        cicloFim: '${m['ciclo_fim']}',
        status: '${m['status']}',
        volume: _d(m['volume']),
        rebateCalculado: _d(m['rebate_calculado']),
        rebateOficial: _dn(m['rebate_oficial']),
      );
}

class LinhaSaving {
  final String mes, categoria;
  final double litros, litrosComBomba, valorPagoComBomba, valorBomba;
  final int qtdAbastecimentos;
  const LinhaSaving({
    required this.mes,
    required this.categoria,
    required this.litros,
    required this.litrosComBomba,
    required this.valorPagoComBomba,
    required this.valorBomba,
    required this.qtdAbastecimentos,
  });
  factory LinhaSaving.fromMap(Map<String, dynamic> m) => LinhaSaving(
        mes: '${m['mes']}',
        categoria: '${m['categoria'] ?? '—'}',
        litros: _d(m['litros']),
        litrosComBomba: _d(m['litros_com_bomba']),
        valorPagoComBomba: _d(m['valor_pago_com_bomba']),
        valorBomba: _d(m['valor_bomba']),
        qtdAbastecimentos: (m['qtd_abastecimentos'] as num?)?.toInt() ?? 0,
      );
}

class TotalSaving {
  final String chave;
  double litros = 0, litrosComBomba = 0, valorPago = 0, valorBomba = 0;
  int qtdAbastecimentos = 0;
  TotalSaving(this.chave);
  double get saving => valorBomba - valorPago;
  // R$ economizados por litro, só nos litros que têm preço de bomba.
  double? get savingPorLitro => litrosComBomba > 0 ? saving / litrosComBomba : null;
  double? get pctSaving => valorBomba > 0 ? saving / valorBomba * 100 : null;
  // Parte dos litros cujo posto tem preço na planilha do cliente.
  double get pctCobertura => litros > 0 ? litrosComBomba / litros * 100 : 0;
}

// Mesma regra de agruparSaving (src/lib/rebate.ts, web).
List<TotalSaving> agruparSaving(List<LinhaSaving> linhas, String Function(LinhaSaving) chaveDe) {
  final mapa = <String, TotalSaving>{};
  for (final l in linhas) {
    final t = mapa.putIfAbsent(chaveDe(l), () => TotalSaving(chaveDe(l)));
    t.litros += l.litros;
    t.litrosComBomba += l.litrosComBomba;
    t.valorPago += l.valorPagoComBomba;
    t.valorBomba += l.valorBomba;
    t.qtdAbastecimentos += l.qtdAbastecimentos;
  }
  return mapa.values.toList();
}

class PostoSemPreco {
  final String cnpj, nome;
  final double litros;
  final bool temPrecoEmOutraData;
  const PostoSemPreco({required this.cnpj, required this.nome, required this.litros, required this.temPrecoEmOutraData});
  factory PostoSemPreco.fromMap(Map<String, dynamic> m) => PostoSemPreco(
        cnpj: '${m['posto_cnpj'] ?? ''}',
        nome: '${m['posto_nome'] ?? ''}',
        litros: _d(m['litros']),
        temPrecoEmOutraData: m['tem_preco_em_outra_data'] == true,
      );
}

enum TomTermometro { ok, atencao, risco, neutro }

// Mesma regra de situacaoTermometro (src/lib/rebate.ts, web).
({String rotulo, TomTermometro tom}) situacaoTermometro(double? pctMeta, double? projecao, double? meta) {
  if (meta == null || meta <= 0 || pctMeta == null) return (rotulo: 'Sem meta cadastrada', tom: TomTermometro.neutro);
  if (pctMeta >= 100) return (rotulo: 'Meta batida', tom: TomTermometro.ok);
  if (projecao != null && projecao >= meta) return (rotulo: 'No ritmo para bater', tom: TomTermometro.ok);
  if (projecao != null && projecao >= meta * 0.9) return (rotulo: 'Perto: acelere um pouco', tom: TomTermometro.atencao);
  return (rotulo: 'Abaixo do ritmo', tom: TomTermometro.risco);
}

const _ordemPeriodo = {'ciclo': 0, 'mensal': 1, 'trimestral': 2, 'anual': 3};

class RebateSavingDados {
  final String? empresaId;
  final String hoje, inicioSaving;
  final List<LinhaTermometro> termometro;
  final List<Apuracao> apuracoes;
  final List<LinhaSaving> saving;
  // Postos que ficaram fora do saving por não terem preço na planilha do cliente.
  final List<PostoSemPreco> postosSemPreco;
  const RebateSavingDados({
    required this.empresaId,
    required this.hoje,
    required this.inicioSaving,
    required this.termometro,
    required this.apuracoes,
    required this.saving,
    this.postosSemPreco = const [],
  });

  // Termômetro agrupado por contrato, na ordem ciclo > mês > trimestre > ano.
  Map<String, List<LinhaTermometro>> get porContrato {
    final m = <String, List<LinhaTermometro>>{};
    for (final t in termometro) {
      m.putIfAbsent(t.contratoId, () => []).add(t);
    }
    for (final l in m.values) {
      l.sort((a, b) => (_ordemPeriodo[a.periodicidade] ?? 9).compareTo(_ordemPeriodo[b.periodicidade] ?? 9));
    }
    return m;
  }
}

// Registro (record) tem igualdade por valor: trocar o filtro na tela recarrega.
typedef FiltroRebateSaving = ({int meses, String dataBase});

final _iso = DateFormat('yyyy-MM-dd');

String inicioMesesAtras(DateTime hoje, int meses) => _iso.format(DateTime(hoje.year, hoje.month - (meses - 1), 1));

final rebateSavingProvider =
    FutureProvider.autoDispose.family<RebateSavingDados, FiltroRebateSaving>((ref, filtro) async {
  final sessao = await ref.watch(sessaoProvider.future);
  final agora = DateTime.now();
  final hoje = _iso.format(agora);
  final inicio = inicioMesesAtras(agora, filtro.meses);
  final empresaId = sessao.empresaId;
  if (empresaId == null) {
    return RebateSavingDados(empresaId: null, hoje: hoje, inicioSaving: inicio, termometro: const [], apuracoes: const [], saving: const []);
  }
  final cliente = SupabaseService.client;

  final respostas = await Future.wait([
    cliente.rpc('cliente_rebate_termometro', params: {'p_empresa_id': empresaId, 'p_data_ref': hoje, 'p_escopo': 'empresa'}),
    cliente.rpc('cliente_saving_veia', params: {
      'p_empresa_id': empresaId,
      'p_data_inicio': inicio,
      'p_data_fim': hoje,
      'p_escopo': 'empresa',
      'p_base_data': filtro.dataBase,
    }),
  ]);
  final termometro = (respostas[0] as List).map((e) => LinhaTermometro.fromMap(Map<String, dynamic>.from(e as Map))).toList();
  final saving = (respostas[1] as List).map((e) => LinhaSaving.fromMap(Map<String, dynamic>.from(e as Map))).toList();

  // Histórico de apurações (RLS: só contratos que o usuário pode ver).
  final ids = termometro.map((t) => t.contratoId).toSet().toList();
  var apuracoes = <Apuracao>[];
  if (ids.isNotEmpty) {
    final rows = await cliente
        .from('rebate_apuracoes')
        .select('contrato_id, ciclo_inicio, ciclo_fim, volume, rebate_calculado, rebate_oficial, status')
        .inFilter('contrato_id', ids)
        .order('ciclo_inicio', ascending: false)
        .limit(12);
    apuracoes = (rows as List).map((e) => Apuracao.fromMap(Map<String, dynamic>.from(e as Map))).toList();
  }

  // Mesma regra da web: com menos de 90% dos litros cobertos, lista quais postos faltam.
  var postosSemPreco = <PostoSemPreco>[];
  final totais = agruparSaving(saving, (_) => 'total');
  if (totais.isNotEmpty && totais.first.pctCobertura < 90) {
    final rows = await cliente.rpc('cliente_saving_postos_sem_preco', params: {
      'p_empresa_id': empresaId,
      'p_data_inicio': inicio,
      'p_data_fim': hoje,
      'p_escopo': 'empresa',
      'p_base_data': filtro.dataBase,
      'p_limite': 5,
    }) as List;
    postosSemPreco = rows.map((e) => PostoSemPreco.fromMap(Map<String, dynamic>.from(e as Map))).toList();
  }

  return RebateSavingDados(
    postosSemPreco: postosSemPreco,
    empresaId: empresaId,
    hoje: hoje,
    inicioSaving: inicio,
    termometro: termometro,
    apuracoes: apuracoes,
    saving: saving,
  );
});
