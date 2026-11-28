import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'ajustes_pdv_provider.dart';

// Alerta fixo no topo enquanto houver pedido de ajuste de abastecimento PDV
// aguardando a decisão do usuário. O toque abre a tela de Pedidos de ajuste do
// próprio app, onde ele aprova ou recusa.
const _ambar = Color(0xFFD97706);

class BannerAjustesPdv extends ConsumerWidget {
  const BannerAjustesPdv({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(ajustesPdvPendentesProvider).valueOrNull ?? 0;
    if (n == 0) return const SizedBox.shrink();
    return Material(
      color: _ambar,
      child: InkWell(
        onTap: () => context.go('/ajustes-pdv'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.edit_note, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  n == 1
                      ? '1 pedido de ajuste de abastecimento aguardando sua decisão'
                      : '$n pedidos de ajuste de abastecimento aguardando sua decisão',
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const Text('Decidir', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const Icon(Icons.chevron_right, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
