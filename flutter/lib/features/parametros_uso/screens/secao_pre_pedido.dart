import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/sessao_provider.dart';
import '../providers/parametros_uso_provider.dart';
import '../services/parametros_uso_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../motoristas/providers/motoristas_provider.dart'
    show Motorista, motoristasClienteProvider;
import '../../veiculos/providers/veiculos_provider.dart'
    show Veiculo, veiculosClienteProvider;

// Fase Pré-Pedido (28/07/2026) — porta de SecaoPrePedido.tsx: diferente dos
// outros 9 tipos de Parâmetros de Uso (listas de regras), é um único
// interruptor por empresa. Quando ligado, todo Plano de Viagem criado a
// partir de uma rota do Roteirizador Inteligente gera automaticamente um
// Pré-Pedido com os pontos de abastecimento pré-agendados, e o
// antifraude/verificar passa a só autorizar abastecimento nesses
// postos/placas (ver planos_viagem_provider.dart, planos_viagem_service.dart
// e roteirizacao_screen.dart).
class SecaoPrePedido extends ConsumerStatefulWidget {
  const SecaoPrePedido({super.key});

  @override
  ConsumerState<SecaoPrePedido> createState() => _SecaoPrePedidoState();
}

class _SecaoPrePedidoState extends ConsumerState<SecaoPrePedido> {
  bool _salvando = false;

  Future<void> _alternar(bool habilitadoAtual) async {
    final pergunta = habilitadoAtual
        ? 'Desativar o Pré-Pedido? Novos Planos de Viagem deixarão de gerar Pré-Pedido, e o antifraude/verificar '
            'deixará de restringir abastecimentos por rota pré-agendada.'
        : 'Ativar o Pré-Pedido? A partir de agora, todo Plano de Viagem criado com rota calculada no Roteirizador '
            'Inteligente vai gerar automaticamente um Pré-Pedido, e abastecimentos passam a ser autorizados só nos '
            'postos/placas pré-agendados.';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
            habilitadoAtual ? 'Desativar Pré-Pedido?' : 'Ativar Pré-Pedido?'),
        content: Text(pergunta),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(habilitadoAtual ? 'Desativar' : 'Ativar'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final sessao = await ref.read(sessaoProvider.future);
    final empresaId = sessao.empresaId;
    if (empresaId == null || !mounted) return;

    setState(() => _salvando = true);
    await ParametrosUsoService().salvarParametroPrePedido(
        empresaId: empresaId, habilitado: !habilitadoAtual);
    ref.invalidate(parametroPrePedidoProvider);
    if (mounted) setState(() => _salvando = false);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(parametroPrePedidoProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erro ao carregar: $e')),
      data: (habilitado) => ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
        children: [
          Text(
            'Quando habilitado, presume-se que uma rota inteligente foi traçada e um Plano de Viagem criado a '
            'partir dela. Esse Plano gera um Pré-Pedido — com número sequencial e os pontos de abastecimento '
            'pré-agendados — e o abastecimento passa a ser restringido: só é autorizado em um posto que conste '
            'como parada pré-agendada daquela placa.',
            style: TextStyle(fontSize: 12, color: AppTheme.grey500),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Switch(
                    value: habilitado,
                    onChanged: _salvando ? null : (_) => _alternar(habilitado),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Pré-Pedido ${habilitado ? 'habilitado' : 'desabilitado'} para este cliente',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (habilitado) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(
                  child: Text('Pré-Pedidos',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                ),
                FilledButton.icon(
                  onPressed: _novo,
                  icon: const Icon(Icons.add),
                  label: const Text('Novo Pré-Pedido'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _lista(),
          ],
        ],
      ),
    );
  }

  Future<void> _novo() async {
    final sessao = await ref.read(sessaoProvider.future);
    final empresaId = sessao.empresaId;
    if (empresaId == null) return;
    final veiculos = await ref.read(veiculosClienteProvider.future);
    final motoristas = await ref.read(motoristasClienteProvider.future);
    final postos = await ref.read(postosNegociadosOpcoesProvider.future);
    if (!mounted) return;
    final criado = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: _FormPrePedido(
          empresaId: empresaId,
          veiculos: veiculos,
          motoristas: motoristas,
          postos: postos,
        ),
      ),
    );
    if (criado == true) {
      ref.invalidate(prePedidosProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Pré-Pedido criado. O motorista vê o OTP no app dele.')));
      }
    }
  }

  Future<void> _cancelar(PrePedidoLinha p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Cancelar Pré-Pedido nº ${p.numero}?'),
        content: const Text('O motorista não poderá mais usá-lo.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Voltar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cancelar Pré-Pedido')),
        ],
      ),
    );
    if (ok != true) return;
    final erro = await ParametrosUsoService().cancelarPrePedido(p.id);
    ref.invalidate(prePedidosProvider);
    if (erro != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
    }
  }

  String _limite(PrePedidoParada pa) {
    if (pa.litros != null) return 'até ${pa.litros} L';
    if (pa.valor != null) {
      return 'até R\$ ${pa.valor!.toStringAsFixed(2).replaceAll('.', ',')}';
    }
    return 'sem limite';
  }

  Widget _lista() {
    final async = ref.watch(prePedidosProvider);
    return async.when(
      loading: () => const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator())),
      error: (e, _) => Text('Erro ao carregar: $e'),
      data: (lista) {
        if (lista.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                  'Nenhum Pré-Pedido criado. Toque em "Novo Pré-Pedido" para gerar o primeiro.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.grey500)),
            ),
          );
        }
        return Column(
          children: [
            for (final p in lista)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                                'Nº ${p.numero} · ${p.placa ?? '—'} · ${p.motoristaNome ?? 'Qualquer motorista'}',
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ),
                          Text(
                              p.status == 'ativo'
                                  ? 'Ativo'
                                  : p.status == 'concluido'
                                      ? 'Concluído'
                                      : 'Cancelado',
                              style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final pa in p.paradas)
                        Text(
                          '${pa.ordem}. ${pa.postoNome ?? pa.postoCnpj} — ${_limite(pa)}${pa.atendido ? ' (atendida)' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: pa.atendido ? AppTheme.grey500 : null,
                            decoration: pa.atendido
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      if (p.status == 'ativo')
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                              onPressed: () => _cancelar(p),
                              child: const Text('Cancelar')),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ParadaForm {
  String? posto; // cnpj
  String tipo = 'litros'; // litros | valor
  final qtd = TextEditingController();
}

class _FormPrePedido extends StatefulWidget {
  final String empresaId;
  final List<Veiculo> veiculos;
  final List<Motorista> motoristas;
  final List<PostoOpcao> postos;
  const _FormPrePedido({
    required this.empresaId,
    required this.veiculos,
    required this.motoristas,
    required this.postos,
  });

  @override
  State<_FormPrePedido> createState() => _FormPrePedidoState();
}

class _FormPrePedidoState extends State<_FormPrePedido> {
  String? _placa;
  String? _motoristaId;
  final List<_ParadaForm> _paradas = [_ParadaForm()];
  bool _salvando = false;
  String? _erro;

  Future<void> _gerar() async {
    if (_placa == null) {
      setState(() => _erro = 'Escolha a placa do veículo.');
      return;
    }
    final lista = <Map<String, dynamic>>[];
    for (var i = 0; i < _paradas.length; i++) {
      final p = _paradas[i];
      final qtd = num.tryParse(p.qtd.text.trim().replaceAll(',', '.'));
      PostoOpcao? posto;
      for (final x in widget.postos) {
        if (x.cnpj == p.posto) posto = x;
      }
      if (posto == null || qtd == null || qtd <= 0) {
        setState(() => _erro =
            'Parada ${i + 1}: escolha o posto e informe uma quantidade maior que zero.');
        return;
      }
      lista.add({
        'posto_cnpj': posto.cnpj,
        'posto_nome': posto.nome,
        'litros': p.tipo == 'litros' ? qtd : null,
        'valor': p.tipo == 'valor' ? qtd : null,
      });
    }
    setState(() {
      _salvando = true;
      _erro = null;
    });
    final erro = await ParametrosUsoService().criarPrePedido(
      empresaId: widget.empresaId,
      placa: _placa!,
      motoristaId: _motoristaId,
      paradas: lista,
    );
    if (!mounted) return;
    if (erro != null) {
      setState(() {
        _salvando = false;
        _erro = erro;
      });
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Novo Pré-Pedido',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _placa,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Veículo (placa)'),
              items: [
                for (final v in widget.veiculos)
                  DropdownMenuItem(
                    value: v.placa,
                    child: Text(
                        '${v.placa}${v.modelo != null ? ' — ${v.marca ?? ''} ${v.modelo}' : ''}',
                        overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => _placa = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              value: _motoristaId,
              isExpanded: true,
              decoration:
                  const InputDecoration(labelText: 'Motorista (opcional)'),
              items: [
                const DropdownMenuItem<String?>(
                    value: null, child: Text('Qualquer motorista')),
                for (final m in widget.motoristas)
                  DropdownMenuItem<String?>(
                      value: m.id,
                      child:
                          Text(m.nomeCompleto, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => _motoristaId = v),
            ),
            const SizedBox(height: 16),
            const Text('Postos de parada',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            for (var i = 0; i < _paradas.length; i++) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _paradas[i].posto,
                isExpanded: true,
                decoration: InputDecoration(labelText: 'Posto ${i + 1}'),
                items: [
                  for (final p in widget.postos)
                    DropdownMenuItem(
                        value: p.cnpj,
                        child: Text(p.nome, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => setState(() => _paradas[i].posto = v),
              ),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _paradas[i].tipo,
                      decoration:
                          const InputDecoration(labelText: 'Limitar por'),
                      items: const [
                        DropdownMenuItem(
                            value: 'litros', child: Text('Volume (L)')),
                        DropdownMenuItem(
                            value: 'valor', child: Text('Valor (R\$)')),
                      ],
                      onChanged: (v) =>
                          setState(() => _paradas[i].tipo = v ?? 'litros'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _paradas[i].qtd,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                          labelText:
                              _paradas[i].tipo == 'litros' ? 'Litros' : 'Valor (R\$)'),
                    ),
                  ),
                  IconButton(
                    onPressed: _paradas.length == 1
                        ? null
                        : () => setState(() => _paradas.removeAt(i)),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ],
            if (widget.postos.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                    'Nenhum posto com negociação aceita para este cliente.',
                    style: TextStyle(fontSize: 12, color: AppTheme.grey500)),
              ),
            TextButton.icon(
              onPressed: () => setState(() => _paradas.add(_ParadaForm())),
              icon: const Icon(Icons.add),
              label: const Text('Adicionar parada'),
            ),
            if (_erro != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_erro!, style: TextStyle(color: AppTheme.fgErro)),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _salvando ? null : _gerar,
                child: Text(_salvando ? 'Gerando...' : 'Gerar Pré-Pedido'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
