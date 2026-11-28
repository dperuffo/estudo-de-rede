import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/sessao_provider.dart';
import '../../../core/services/supabase_service.dart';

// Painéis 10, 11 e 12 do Dashboard (KMV-315), espelhando a web
// (src/app/(dashboard)/dashboard/_components/SecaoIndicadoresAvancados.tsx):
//   10. Preço pago vs. referência ANP  (RPC cliente_saving_anp)
//   11. Mix de combustíveis            (RPC cliente_mix_combustiveis)
//   12. Não autorizadas por motivo     (RPC cliente_nao_autorizadas_motivo)
// + drill-down do painel 10 (RPC cliente_preco_anp_detalhe, agregado aqui no
// app — port de src/lib/precoAnpDetalhe.ts).
// Convenção de sinais: no painel 10, diferenca = ref - pago (>0 = economia);
// no drill-down, impacto = pago - ref (>0 = pagou ACIMA da ANP).

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

double _d(dynamic v) => (v as num?)?.toDouble() ?? 0;
int _i(dynamic v) => (v as num?)?.toInt() ?? 0;

// "Best effort": se a RPC falhar (timeout etc.), o painel vira "sem dados"
// em vez de derrubar os outros.
Future<List> _rpcSeguro(Future rpcFuture) async {
  try {
    return (await rpcFuture) as List;
  } catch (_) {
    return const [];
  }
}

/// Nomes amigáveis das categorias ANP (mesmo mapa da web).
const nomeCategoriaAnp = {
  'GASOLINA COMUM': 'Gasolina comum',
  'GASOLINA ADITIVADA': 'Gasolina aditivada / alta octanagem',
  'ETANOL HIDRATADO': 'Etanol',
  'ETANOL': 'Etanol',
  'OLEO DIESEL': 'Diesel S-500',
  'OLEO DIESEL S10': 'Diesel S-10',
  'GNV': 'GNV',
};

class LinhaSavingAnp {
  final String mes; // yyyy-mm-01
  final String categoria;
  final double litros;
  final double litrosComReferencia;
  final double valorPago;
  final double valorReferencia;
  const LinhaSavingAnp({
    required this.mes,
    required this.categoria,
    required this.litros,
    required this.litrosComReferencia,
    required this.valorPago,
    required this.valorReferencia,
  });
}

class ResumoSavingAnp {
  final double pago;
  final double ref;
  final double diferenca; // ref - pago: >0 economia, <0 acima da ANP
  final double pct;
  final double cobertura;
  final double litrosRef;
  const ResumoSavingAnp(this.pago, this.ref, this.diferenca, this.pct,
      this.cobertura, this.litrosRef);
}

ResumoSavingAnp resumirSaving(Iterable<LinhaSavingAnp> linhas) {
  final pago = linhas.fold<double>(0, (s, l) => s + l.valorPago);
  final ref = linhas.fold<double>(0, (s, l) => s + l.valorReferencia);
  final litros = linhas.fold<double>(0, (s, l) => s + l.litros);
  final litrosRef =
      linhas.fold<double>(0, (s, l) => s + l.litrosComReferencia);
  return ResumoSavingAnp(
    pago,
    ref,
    ref - pago,
    ref > 0 ? (ref - pago) / ref * 100 : 0,
    litros > 0 ? litrosRef / litros * 100 : 0,
    litrosRef,
  );
}

class LinhaMix {
  final String categoria; // Frota pesada | Frota leve | GNV | Aditivo (Arla)
  final String produto;
  final double litros;
  final double valor;
  const LinhaMix(
      {required this.categoria,
      required this.produto,
      required this.litros,
      required this.valor});
}

class LinhaNaoAutorizada {
  final String motivo;
  final String tipo; // recusada | cancelada
  final int qtd;
  final int qtdVeiculos;
  final int qtdPostos;
  final int totalPeriodo;
  const LinhaNaoAutorizada({
    required this.motivo,
    required this.tipo,
    required this.qtd,
    required this.qtdVeiculos,
    required this.qtdPostos,
    required this.totalPeriodo,
  });
}

class PaineisKmvDados {
  final bool temEmpresa;
  final int ano;
  final int mes;
  final List<LinhaSavingAnp> savingAnp; // 6 meses
  final List<LinhaMix> mix;
  final List<LinhaNaoAutorizada> naoAutorizadas;
  const PaineisKmvDados({
    required this.temEmpresa,
    required this.ano,
    required this.mes,
    required this.savingAnp,
    required this.mix,
    required this.naoAutorizadas,
  });

  String get mesIso => '$ano-${mes.toString().padLeft(2, '0')}-01';
}

({String inicio, String fim}) _janelaMes(int ano, int mes) {
  final agora = DateTime.now();
  final diasNoMes = DateTime(ano, mes + 1, 0).day;
  final isMesAtual = ano == agora.year && mes == agora.month;
  final isMesFuturo =
      ano > agora.year || (ano == agora.year && mes > agora.month);
  final dia = isMesAtual ? agora.day : (isMesFuturo ? 1 : diasNoMes);
  return (inicio: _iso(DateTime(ano, mes, 1)), fim: _iso(DateTime(ano, mes, dia)));
}

final paineisKmvProvider = FutureProvider.autoDispose
    .family<PaineisKmvDados, ({int ano, int mes})>((ref, periodo) async {
  final sessao = await ref.watch(sessaoProvider.future);
  final empresaId = sessao.empresaId;
  if (empresaId == null) {
    return PaineisKmvDados(
        temEmpresa: false,
        ano: periodo.ano,
        mes: periodo.mes,
        savingAnp: const [],
        mix: const [],
        naoAutorizadas: const []);
  }
  final supabase = SupabaseService.client;
  final janela = _janelaMes(periodo.ano, periodo.mes);
  // Painel 10 mostra 6 meses (o selecionado e os 5 anteriores).
  final inicio6m = _iso(DateTime(periodo.ano, periodo.mes - 5, 1));

  final r = await Future.wait([
    _rpcSeguro(supabase.rpc('cliente_saving_anp', params: {
      'p_empresa_id': empresaId,
      'p_data_inicio': inicio6m,
      'p_data_fim': janela.fim,
    })),
    _rpcSeguro(supabase.rpc('cliente_mix_combustiveis', params: {
      'p_empresa_id': empresaId,
      'p_data_inicio': janela.inicio,
      'p_data_fim': janela.fim,
    })),
    _rpcSeguro(supabase.rpc('cliente_nao_autorizadas_motivo', params: {
      'p_empresa_id': empresaId,
      'p_data_inicio': janela.inicio,
      'p_data_fim': janela.fim,
    })),
  ]);

  return PaineisKmvDados(
    temEmpresa: true,
    ano: periodo.ano,
    mes: periodo.mes,
    savingAnp: r[0].map((e) {
      final m = e as Map<String, dynamic>;
      return LinhaSavingAnp(
        mes: (m['mes'] as String).substring(0, 10),
        categoria: m['categoria'] as String? ?? '—',
        litros: _d(m['litros']),
        litrosComReferencia: _d(m['litros_com_referencia']),
        valorPago: _d(m['valor_pago_com_referencia']),
        valorReferencia: _d(m['valor_referencia']),
      );
    }).toList(),
    mix: r[1].map((e) {
      final m = e as Map<String, dynamic>;
      return LinhaMix(
        categoria: m['categoria'] as String? ?? '—',
        produto: m['produto'] as String? ?? '—',
        litros: _d(m['litros']),
        valor: _d(m['valor']),
      );
    }).toList(),
    naoAutorizadas: r[2].map((e) {
      final m = e as Map<String, dynamic>;
      return LinhaNaoAutorizada(
        motivo: m['motivo'] as String? ?? '—',
        tipo: m['tipo'] as String? ?? 'recusada',
        qtd: _i(m['qtd']),
        qtdVeiculos: _i(m['qtd_veiculos']),
        qtdPostos: _i(m['qtd_postos']),
        totalPeriodo: _i(m['total_periodo']),
      );
    }).toList(),
  );
});

// ---------------------------------------------------------------------------
// Drill-down do painel 10 (port de src/lib/precoAnpDetalhe.ts)
// ---------------------------------------------------------------------------

class RegistroAnp {
  final String id;
  final String data; // yyyy-mm-dd
  final String? placa;
  final String? motorista;
  final String? postoCnpj;
  final String? postoNome;
  final String? municipio;
  final String? uf;
  final String? produto;
  final String categoria;
  final double litros;
  final double valor;
  final double ref; // R$/L de referência
  final String nivelRef; // municipio | estado | brasil
  const RegistroAnp({
    required this.id,
    required this.data,
    required this.placa,
    required this.motorista,
    required this.postoCnpj,
    required this.postoNome,
    required this.municipio,
    required this.uf,
    required this.produto,
    required this.categoria,
    required this.litros,
    required this.valor,
    required this.ref,
    required this.nivelRef,
  });

  double get impacto => valor - litros * ref;
  double get precoPago => litros > 0 ? valor / litros : 0;
}

class LinhaAgregadaAnp {
  final String chave;
  final String rotulo;
  final String? sub;
  final double litros;
  final double pago;
  final double ref;
  final int qtd;
  final int refMunicipio;
  const LinhaAgregadaAnp({
    required this.chave,
    required this.rotulo,
    required this.sub,
    required this.litros,
    required this.pago,
    required this.ref,
    required this.qtd,
    required this.refMunicipio,
  });
  double get impacto => pago - ref; // >0 = acima da ANP
  double get precoPago => litros > 0 ? pago / litros : 0;
  double get precoRef => litros > 0 ? ref / litros : 0;
  double get pct => ref > 0 ? (pago - ref) / ref * 100 : 0;
}

class SugestaoPostoAnp {
  final String postoAtual;
  final String municipio;
  final double litros;
  final double precoAtual;
  final String melhorPosto;
  final double melhorPreco;
  final double economia;
  const SugestaoPostoAnp({
    required this.postoAtual,
    required this.municipio,
    required this.litros,
    required this.precoAtual,
    required this.melhorPosto,
    required this.melhorPreco,
    required this.economia,
  });
}

class ResumoAnp {
  final double pago;
  final double ref;
  final double litros;
  final int qtd;
  const ResumoAnp(this.pago, this.ref, this.litros, this.qtd);
  double get impacto => pago - ref;
  double get pct => ref > 0 ? (pago - ref) / ref * 100 : 0;
}

ResumoAnp resumirAnp(List<RegistroAnp> regs) => ResumoAnp(
      regs.fold<double>(0, (s, r) => s + r.valor),
      regs.fold<double>(0, (s, r) => s + r.litros * r.ref),
      regs.fold<double>(0, (s, r) => s + r.litros),
      regs.length,
    );

List<LinhaAgregadaAnp> _agrupar(List<RegistroAnp> regs,
    ({String chave, String rotulo, String? sub}) Function(RegistroAnp) chaveDe) {
  final mapa = <String, List<RegistroAnp>>{};
  final meta = <String, ({String chave, String rotulo, String? sub})>{};
  for (final r in regs) {
    final k = chaveDe(r);
    mapa.putIfAbsent(k.chave, () => []).add(r);
    meta[k.chave] = k;
  }
  return mapa.entries.map((e) {
    final lista = e.value;
    return LinhaAgregadaAnp(
      chave: e.key,
      rotulo: meta[e.key]!.rotulo,
      sub: meta[e.key]!.sub,
      litros: lista.fold<double>(0, (s, r) => s + r.litros),
      pago: lista.fold<double>(0, (s, r) => s + r.valor),
      ref: lista.fold<double>(0, (s, r) => s + r.litros * r.ref),
      qtd: lista.length,
      refMunicipio: lista.where((r) => r.nivelRef == 'municipio').length,
    );
  }).toList();
}

int _porImpacto(LinhaAgregadaAnp a, LinhaAgregadaAnp b) =>
    b.impacto.compareTo(a.impacto);

List<LinhaAgregadaAnp> agruparPorPostoAnp(List<RegistroAnp> regs) => _agrupar(
      regs,
      (r) => (
        chave: r.postoCnpj ?? 'sem-posto',
        rotulo: (r.postoNome?.trim().isNotEmpty ?? false)
            ? r.postoNome!.trim()
            : 'Posto não informado',
        sub: [r.municipio, r.uf]
                .whereType<String>()
                .where((s) => s.isNotEmpty)
                .join(' / ')
                .isEmpty
            ? null
            : [r.municipio, r.uf]
                .whereType<String>()
                .where((s) => s.isNotEmpty)
                .join(' / '),
      ),
    )..sort(_porImpacto);

List<LinhaAgregadaAnp> agruparPorMunicipioAnp(List<RegistroAnp> regs) =>
    _agrupar(
      regs,
      (r) => (
        chave: '${r.municipio ?? ''}|${r.uf ?? ''}',
        rotulo: (r.municipio?.trim().isNotEmpty ?? false)
            ? r.municipio!.trim()
            : 'Município não informado',
        sub: r.uf,
      ),
    )..sort(_porImpacto);

/// Segunda-feira da semana da data (aritmética de calendário, sem fuso).
String inicioSemanaAnp(String iso) {
  final p = iso.split('-').map(int.parse).toList();
  final dt = DateTime.utc(p[0], p[1], p[2]);
  final seg = dt.subtract(Duration(days: dt.weekday - 1));
  return seg.toIso8601String().substring(0, 10);
}

List<LinhaAgregadaAnp> agruparPorSemanaAnp(List<RegistroAnp> regs) {
  final l = _agrupar(regs, (r) {
    final s = inicioSemanaAnp(r.data);
    return (chave: s, rotulo: s, sub: null);
  });
  l.sort((a, b) => a.chave.compareTo(b.chave));
  return l;
}

List<RegistroAnp> maioresDesviosAnp(List<RegistroAnp> regs, {int limite = 20}) {
  final l = regs.where((r) => r.impacto > 0).toList()
    ..sort((a, b) => b.impacto.compareTo(a.impacto));
  return l.take(limite).toList();
}

/// Para cada posto acima da referência, o posto mais barato da MESMA cidade
/// que a frota já usou (mínimo de [minLitrosMelhor] L) e a economia estimada.
List<SugestaoPostoAnp> sugerirPostosMelhoresAnp(List<RegistroAnp> regs,
    {double minLitrosMelhor = 100}) {
  final porCidade = <String, List<RegistroAnp>>{};
  for (final r in regs) {
    if (r.postoCnpj == null || r.municipio == null) continue;
    porCidade.putIfAbsent('${r.municipio}|${r.uf}', () => []).add(r);
  }
  final saida = <SugestaoPostoAnp>[];
  porCidade.forEach((k, lista) {
    final postos =
        agruparPorPostoAnp(lista).where((p) => p.chave != 'sem-posto').toList();
    final candidatos = postos.where((p) => p.litros >= minLitrosMelhor).toList()
      ..sort((a, b) => a.precoPago.compareTo(b.precoPago));
    if (candidatos.isEmpty) return;
    final melhor = candidatos.first;
    for (final p in postos) {
      if (p.chave == melhor.chave || p.precoPago <= melhor.precoPago) continue;
      final economia = (p.precoPago - melhor.precoPago) * p.litros;
      if (economia < 1) continue;
      saida.add(SugestaoPostoAnp(
        postoAtual: p.rotulo,
        municipio: k.split('|').first,
        litros: p.litros,
        precoAtual: p.precoPago,
        melhorPosto: melhor.rotulo,
        melhorPreco: melhor.precoPago,
        economia: economia,
      ));
    }
  });
  saida.sort((a, b) => b.economia.compareTo(a.economia));
  return saida;
}

final precoAnpDetalheProvider = FutureProvider.autoDispose
    .family<List<RegistroAnp>, ({int ano, int mes})>((ref, periodo) async {
  final sessao = await ref.watch(sessaoProvider.future);
  final empresaId = sessao.empresaId;
  if (empresaId == null) return const [];
  final janela = _janelaMes(periodo.ano, periodo.mes);
  // Sem _rpcSeguro: aqui o erro deve aparecer na tela (tela dedicada).
  final raw = await SupabaseService.client.rpc('cliente_preco_anp_detalhe',
      params: {
        'p_empresa_id': empresaId,
        'p_data_inicio': janela.inicio,
        'p_data_fim': janela.fim,
      }) as List;
  return raw.map((e) {
    final m = e as Map<String, dynamic>;
    return RegistroAnp(
      id: '${m['id']}',
      data: (m['d'] as String).substring(0, 10),
      placa: m['pl'] as String?,
      motorista: m['mo'] as String?,
      postoCnpj: m['pc'] as String?,
      postoNome: m['pn'] as String?,
      municipio: m['mu'] as String?,
      uf: m['uf'] as String?,
      produto: m['pr'] as String?,
      categoria: m['ct'] as String? ?? '—',
      litros: _d(m['l']),
      valor: _d(m['v']),
      ref: _d(m['rf']),
      nivelRef: m['nv'] as String? ?? 'brasil',
    );
  }).toList();
});
