import 'models/tipo_movimentacao.dart';
import 'services/gerenciador_financeiro.dart';

/// Carrega movimentações de exemplo (dados fictícios) para testes e demonstração.
void carregarDadosFicticios(GerenciadorFinanceiro gerenciador) {
  const exemplos = [
    ('Salário do mês', 3500.00, TipoMovimentacao.receita, 'Salário'),
    ('Projeto freelance', 800.00, TipoMovimentacao.receita, 'Extra'),
    ('Compras no mercado', 420.50, TipoMovimentacao.despesa, 'Alimentação'),
    ('Jantar no restaurante', 85.90, TipoMovimentacao.despesa, 'Alimentação'),
    ('Passagens de ônibus', 120.00, TipoMovimentacao.despesa, 'Transporte'),
    ('Assinatura de streaming', 39.90, TipoMovimentacao.despesa, 'Lazer'),
    ('Aluguel', 1200.00, TipoMovimentacao.despesa, 'Moradia'),
    ('Remédios', 67.30, TipoMovimentacao.despesa, 'Saúde'),
  ];

  for (final (descricao, valor, tipo, categoria) in exemplos) {
    gerenciador.adicionar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );
  }
}
