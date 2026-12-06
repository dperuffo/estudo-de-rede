import 'package:flutter_test/flutter_test.dart';
import 'package:fni_gestao_frotas/features/rebate_saving/providers/rebate_saving_provider.dart';

LinhaSaving _l({String categoria = 'Diesel', double litros = 0, double comBomba = 0, double pago = 0, double bomba = 0, int qtd = 0}) =>
    LinhaSaving(
      mes: '2026-11-01',
      categoria: categoria,
      litros: litros,
      litrosComBomba: comBomba,
      valorPagoComBomba: pago,
      valorBomba: bomba,
      qtdAbastecimentos: qtd,
    );

void main() {
  test('agruparSaving soma e calcula saving só nos litros com bomba (igual à web)', () {
    final t = agruparSaving([
      _l(litros: 100, comBomba: 100, pago: 580, bomba: 620, qtd: 2),
      _l(categoria: 'Gasolina', litros: 50, qtd: 1),
    ], (_) => 'total')
        .first;
    expect(t.litros, 150);
    expect(t.saving, 40);
    expect(t.savingPorLitro, 0.4);
    expect(t.pctSaving!, closeTo(6.45, 0.01));
    expect(t.pctCobertura, closeTo(66.67, 0.01));
    expect(t.qtdAbastecimentos, 3);
  });

  test('sem preço de bomba não inventa saving', () {
    final t = agruparSaving([_l(litros: 10)], (l) => l.categoria).first;
    expect(t.saving, 0);
    expect(t.savingPorLitro, isNull);
    expect(t.pctSaving, isNull);
  });

  test('situacaoTermometro segue a regra da web', () {
    expect(situacaoTermometro(null, null, null).tom, TomTermometro.neutro);
    expect(situacaoTermometro(100, 5000, 5000).rotulo, 'Meta batida');
    expect(situacaoTermometro(60, 5200, 5000).tom, TomTermometro.ok);
    expect(situacaoTermometro(60, 4600, 5000).tom, TomTermometro.atencao);
    expect(situacaoTermometro(30, 3000, 5000).tom, TomTermometro.risco);
  });

  test('início do período de saving volta N-1 meses no dia 1', () {
    expect(inicioMesesAtras(DateTime(2026, 12, 6), 6), '2026-07-01');
    expect(inicioMesesAtras(DateTime(2026, 2, 15), 3), '2025-12-01');
  });
}
