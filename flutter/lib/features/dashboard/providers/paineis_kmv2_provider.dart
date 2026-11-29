import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/sessao_provider.dart';
import '../../../core/services/supabase_service.dart';

// Painéis 13 a 19 do Dashboard (KMV-315), espelhando a web. Todas as RPCs
// devolvem um jsonb (objeto) — guardamos o mapa cru e os widgets leem os campos.
//   13 cliente_frota_ativa · 14 cliente_qualidade_hodometro · 15 cliente_desvios_abastecimento
//   16 cliente_rankings_extremos · 17 cliente_gasto_projecao · 18 cliente_nf_pendente
//   19 cliente_negociado_vs_nao

class PaineisKmv2Dados {
  final bool temEmpresa;
  final int ano;
  final int mes;
  final Map<String, dynamic>? frotaAtiva;
  final Map<String, dynamic>? hodometro;
  final Map<String, dynamic>? desvios;
  final Map<String, dynamic>? rankings;
  final Map<String, dynamic>? gastoProj;
  final Map<String, dynamic>? nfPendente;
  final Map<String, dynamic>? negociado;
  const PaineisKmv2Dados({
    required this.temEmpresa,
    required this.ano,
    required this.mes,
    this.frotaAtiva,
    this.hodometro,
    this.desvios,
    this.rankings,
    this.gastoProj,
    this.nfPendente,
    this.negociado,
  });
}

String _iso(DateTime d) => d.toIso8601String().substring(0, 10);

// "Best effort": falha/timeout vira null (painel "sem dados") sem derrubar os outros.
Future<Map<String, dynamic>?> _rpcMapa(Future rpcFuture) async {
  try {
    final r = await rpcFuture;
    if (r is Map) return Map<String, dynamic>.from(r);
    if (r is List && r.isNotEmpty && r.first is Map) {
      return Map<String, dynamic>.from(r.first as Map);
    }
    return null;
  } catch (_) {
    return null;
  }
}

final paineisKmv2Provider = FutureProvider.autoDispose
    .family<PaineisKmv2Dados, ({int ano, int mes})>((ref, periodo) async {
  final sessao = await ref.watch(sessaoProvider.future);
  final empresaId = sessao.empresaId;
  if (empresaId == null) {
    return PaineisKmv2Dados(
        temEmpresa: false, ano: periodo.ano, mes: periodo.mes);
  }
  final agora = DateTime.now();
  final diasNoMes = DateTime(periodo.ano, periodo.mes + 1, 0).day;
  final mesAtual = periodo.ano == agora.year && periodo.mes == agora.month;
  final futuro = periodo.ano > agora.year ||
      (periodo.ano == agora.year && periodo.mes > agora.month);
  final dia = mesAtual ? agora.day : (futuro ? 1 : diasNoMes);
  final params = {
    'p_empresa_id': empresaId,
    'p_data_inicio': _iso(DateTime(periodo.ano, periodo.mes, 1)),
    'p_data_fim': _iso(DateTime(periodo.ano, periodo.mes, dia)),
  };
  final s = SupabaseService.client;
  final r = await Future.wait([
    _rpcMapa(s.rpc('cliente_frota_ativa', params: params)),
    _rpcMapa(s.rpc('cliente_qualidade_hodometro', params: params)),
    _rpcMapa(s.rpc('cliente_desvios_abastecimento', params: params)),
    _rpcMapa(s.rpc('cliente_rankings_extremos', params: params)),
    _rpcMapa(s.rpc('cliente_gasto_projecao', params: params)),
    _rpcMapa(s.rpc('cliente_nf_pendente', params: params)),
    _rpcMapa(s.rpc('cliente_negociado_vs_nao', params: params)),
  ]);
  return PaineisKmv2Dados(
    temEmpresa: true,
    ano: periodo.ano,
    mes: periodo.mes,
    frotaAtiva: r[0],
    hodometro: r[1],
    desvios: r[2],
    rankings: r[3],
    gastoProj: r[4],
    nfPendente: r[5],
    negociado: r[6],
  );
});
