import 'tipo_movimentacao.dart';

/// Uma receita ou despesa registrada no gerenciador.
class Movimentacao {
  final int id;
  final String descricao;
  final double valor;
  final TipoMovimentacao tipo;
  final String categoria;

  Movimentacao({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
  });

  bool get ehReceita => tipo == TipoMovimentacao.receita;
  bool get ehDespesa => tipo == TipoMovimentacao.despesa;

  @override
  String toString() =>
      'Movimentacao(id: $id, ${tipo.rotulo}, $categoria, $descricao, $valor)';
}
