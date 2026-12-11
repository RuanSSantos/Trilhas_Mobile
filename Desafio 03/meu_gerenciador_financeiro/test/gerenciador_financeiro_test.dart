import 'package:meu_gerenciador_financeiro/meu_gerenciador_financeiro.dart';
import 'package:test/test.dart';

void main() {
  late GerenciadorFinanceiro g;

  setUp(() {
    g = GerenciadorFinanceiro();
    carregarDadosFicticios(g);
  });

  test('calcula receitas, despesas e saldo', () {
    expect(g.totalReceitas, closeTo(4300.00, 0.001));
    expect(g.totalDespesas, closeTo(1933.60, 0.001));
    expect(g.saldo, closeTo(2366.40, 0.001));
  });

  test('agrupa despesas por categoria', () {
    final mapa = g.gastosPorCategoria();
    expect(mapa['Alimentação'], closeTo(506.40, 0.001));
    expect(mapa.containsKey('Salário'), isFalse);
  });

  test('filtra por tipo e por categoria', () {
    expect(g.filtrarPorTipo(TipoMovimentacao.receita).length, 2);
    expect(g.filtrarPorCategoria('alimentação').length, 2);
  });

  test('remover atualiza o saldo e rejeita ID inexistente', () {
    g.remover(7); // Aluguel (R$ 1.200,00)
    expect(g.saldo, closeTo(3566.40, 0.001));
    expect(() => g.remover(999), throwsA(isA<ValidacaoException>()));
  });

  test('rejeita dados inválidos', () {
    expect(
      () => g.adicionar(
        descricao: '  ',
        valor: 10,
        tipo: TipoMovimentacao.despesa,
        categoria: 'X',
      ),
      throwsA(isA<ValidacaoException>()),
    );
    expect(() => Validador.valorPositivo('abc'),
        throwsA(isA<ValidacaoException>()));
    expect(() => Validador.valorPositivo('-5'),
        throwsA(isA<ValidacaoException>()));
    expect(() => Validador.valorPositivo('NaN'),
        throwsA(isA<ValidacaoException>()));
    expect(Validador.valorPositivo('1.234,56'), 1234.56);
  });

  test('formata em reais', () {
    expect(formatarReais(1234.5), 'R\$ 1.234,50');
    expect(formatarReais(-80), '-R\$ 80,00');
    expect(formatarReais(0), 'R\$ 0,00');
  });
}
