import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import 'ajustes_pdv_provider.dart';
import 'ajustes_pdv_service.dart';

final _dataHora = DateFormat('dd/MM/yyyy HH:mm');

// 06/10/2026 — Pedidos de ajuste de abastecimento PDV: o gestor do cliente vê
// o que o posto quer mudar (antes → depois) e aprova ou recusa aqui mesmo.
// Recusar exige motivo (a regra também é validada no banco).
const _ambar = Color(0xFFF59E0B);
const _verde = Color(0xFF22C55E);
const _vermelho = Color(0xFFEF4444);

const _rotulos = {
  'placa': 'Placa',
  'motorista_nome': 'Motorista',
  'motorista_cpf': 'CPF do motorista',
  'combustivel': 'Combustível',
  'litros': 'Litros',
  'preco_litro': 'Preço por litro',
  'valor_total_combustivel': 'Valor do combustível (R\$)',
  'valor_total_itens_extra': 'Valor de itens extra (R\$)',
  'valor_total_transacao': 'Total da transação (R\$)',
  'forma_pagamento': 'Forma de pagamento',
  'hodometro': 'Hodômetro',
  'bomba': 'Bomba',
  'bico': 'Bico',
  'data_abastecimento': 'Data/hora',
};

String _mostrar(dynamic v) => (v == null || v.toString().isEmpty) ? '—' : v.toString();

class AjustesPdvScreen extends ConsumerWidget {
  const AjustesPdvScreen({super.key});

  Future<void> _decidir(BuildContext context, WidgetRef ref, AjustePdv a, bool aprovar) async {
    final ctrl = TextEditingController();
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(aprovar ? 'Aprovar ajuste' : 'Recusar ajuste'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: aprovar ? 'Observação (opcional)' : 'Motivo da recusa (obrigatório)',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (!aprovar && ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: Text(aprovar ? 'Aprovar' : 'Recusar'),
          ),
        ],
      ),
    );
    if (confirmou != true || !context.mounted) return;
    final erro = await AjustesPdvService().decidir(id: a.id, aprovar: aprovar, motivo: ctrl.text);
    if (!context.mounted) return;
    if (erro != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    }
    ref.invalidate(ajustesPdvListaProvider);
    ref.invalidate(ajustesPdvPendentesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ajustesPdvListaProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(decoration: BoxDecoration(gradient: AppTheme.glassNavGradient)),
        foregroundColor: AppTheme.glassTexto,
        iconTheme: IconThemeData(color: AppTheme.glassIcone),
        title: const Text('Pedidos de ajuste (PDV)'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(ajustesPdvListaProvider),
        child: async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => ListView(children: const [
            Padding(
              padding: EdgeInsets.all(24),
              child: Text('Não consegui carregar agora. Puxe pra baixo para tentar de novo.', textAlign: TextAlign.center),
            ),
          ]),
          data: (lista) {
            if (lista.isEmpty) {
              return ListView(children: const [
                Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Nenhum pedido de ajuste.', textAlign: TextAlign.center),
                ),
              ]);
            }
            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: lista.length,
              itemBuilder: (_, i) => _cartao(context, ref, lista[i]),
            );
          },
        ),
      ),
    );
  }

  Widget _cartao(BuildContext context, WidgetRef ref, AjustePdv a) {
    const cores = {
      'pendente': _ambar,
      'aprovado': _verde,
      'recusado': _vermelho,
      'cancelado': Color(0xFF9CA3AF),
    };
    const rotulosStatus = {
      'pendente': 'Aguardando decisão',
      'aprovado': 'Aprovado',
      'recusado': 'Recusado',
      'cancelado': 'Cancelado',
    };
    final cor = cores[a.status] ?? _ambar;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Código ${a.codigo}', style: TextStyle(fontSize: 11, color: AppTheme.glassTextoMuted)),
                      Text(a.placa ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        '${a.solicitanteLado == 'posto' ? (a.postoNome ?? 'Posto') : 'Cliente'} · ${_dataHora.format(a.criadoEm)}',
                        style: TextStyle(fontSize: 12, color: AppTheme.glassTextoMuted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: cor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(rotulosStatus[a.status] ?? a.status,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: cor)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final k in a.alteracoes.keys)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '${_rotulos[k] ?? k}: ', style: const TextStyle(fontSize: 13)),
                  TextSpan(
                    text: _mostrar(a.originais[k]),
                    style: TextStyle(
                        fontSize: 13, decoration: TextDecoration.lineThrough, color: AppTheme.glassTextoMuted),
                  ),
                  const TextSpan(text: ' → ', style: TextStyle(fontSize: 13)),
                  TextSpan(
                    text: _mostrar(a.alteracoes[k]),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ])),
              ),
            if ((a.motivo ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Motivo do pedido: ${a.motivo}', style: const TextStyle(fontSize: 12)),
            ],
            if (a.status != 'pendente' && a.decididoPor != null) ...[
              const SizedBox(height: 6),
              Text(
                '${rotulosStatus[a.status] ?? a.status} por ${a.decididoPor}'
                '${a.decididoEm != null ? ' em ${_dataHora.format(a.decididoEm!)}' : ''}'
                '${(a.decisaoMotivo ?? '').isNotEmpty ? ' — Motivo: ${a.decisaoMotivo}' : ''}',
                style: TextStyle(fontSize: 12, color: AppTheme.glassTextoMuted),
              ),
            ],
            if (a.possoDecidir) ...[
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _decidir(context, ref, a, false),
                    child: const Text('Recusar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _decidir(context, ref, a, true),
                    child: const Text('Aprovar'),
                  ),
                ),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}
