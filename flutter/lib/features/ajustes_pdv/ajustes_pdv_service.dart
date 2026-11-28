import '../../core/services/supabase_service.dart';

// 06/10/2026 (pedido do Daniel: decidir pedido de ajuste de abastecimento PDV
// direto no PWA Cliente, sem abrir o painel web) — porta de ajustes-pdv/ (web).
// Toda a regra (quem pode decidir, motivo obrigatório na recusa, aplicação das
// alterações) mora nas RPCs SECURITY DEFINER; aqui só chamamos e mostramos a
// mensagem que voltar.
class AjustePdv {
  final String id;
  final String codigo;
  final String? placa;
  // pendente | aprovado | recusado | cancelado
  final String status;
  // posto | cliente
  final String solicitanteLado;
  final String? motivo;
  final Map<String, dynamic> alteracoes;
  final Map<String, dynamic> originais;
  final String? criadoPor;
  final DateTime criadoEm;
  final String? decididoPor;
  final DateTime? decididoEm;
  final String? decisaoMotivo;
  final String? postoNome;
  final bool possoDecidir;

  const AjustePdv({
    required this.id,
    required this.codigo,
    required this.placa,
    required this.status,
    required this.solicitanteLado,
    required this.motivo,
    required this.alteracoes,
    required this.originais,
    required this.criadoPor,
    required this.criadoEm,
    required this.decididoPor,
    required this.decididoEm,
    required this.decisaoMotivo,
    required this.postoNome,
    required this.possoDecidir,
  });

  factory AjustePdv.fromMap(Map<String, dynamic> m) => AjustePdv(
        id: m['id'].toString(),
        codigo: (m['codigo'] ?? '').toString(),
        placa: m['placa'] as String?,
        status: m['status'] as String? ?? 'pendente',
        solicitanteLado: m['solicitanteLado'] as String? ?? 'posto',
        motivo: m['motivo'] as String?,
        alteracoes: Map<String, dynamic>.from((m['alteracoes'] as Map?) ?? const {}),
        originais: Map<String, dynamic>.from((m['originais'] as Map?) ?? const {}),
        criadoPor: m['criadoPor'] as String?,
        criadoEm: DateTime.parse(m['criadoEm'] as String).toLocal(),
        decididoPor: m['decididoPor'] as String?,
        decididoEm: m['decididoEm'] == null ? null : DateTime.parse(m['decididoEm'] as String).toLocal(),
        decisaoMotivo: m['decisaoMotivo'] as String?,
        postoNome: m['postoNome'] as String?,
        possoDecidir: m['possoDecidir'] == true,
      );
}

class AjustesPdvService {
  final _supabase = SupabaseService.client;

  Future<List<AjustePdv>> listar() async {
    final resp = await _supabase.rpc('meus_ajustes_pdv');
    return (resp as List).map((m) => AjustePdv.fromMap(m as Map<String, dynamic>)).toList();
  }

  static const _mensagens = {
    'motivo_recusa_obrigatorio': 'Informe o motivo da recusa.',
    'ja_decidido': 'Este pedido já foi decidido.',
    'sem_permissao': 'Você não tem permissão para decidir este pedido.',
    'nao_encontrado': 'Pedido não encontrado.',
    'campo_invalido': 'O pedido tem um campo inválido.',
  };

  /// Devolve null em sucesso, ou a mensagem de erro.
  Future<String?> decidir({required String id, required bool aprovar, String? motivo}) async {
    try {
      final resp = await _supabase.rpc('decidir_ajuste_pdv', params: {
        'p_ajuste_id': id,
        'p_aprovar': aprovar,
        'p_motivo': (motivo ?? '').trim().isEmpty ? null : motivo!.trim(),
      });
      final status = (resp as Map<String, dynamic>)['status'] as String? ?? '';
      if (status == 'ok') return null;
      return _mensagens[status] ?? 'Não consegui registrar a decisão.';
    } catch (_) {
      return 'Não consegui registrar a decisão agora. Tente de novo.';
    }
  }
}
