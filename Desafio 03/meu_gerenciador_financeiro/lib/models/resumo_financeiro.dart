/// Resultado do cálculo do resumo financeiro.
class ResumoFinanceiro {
  final double totalReceitas;
  final double totalDespesas;
  final Map<String, double> gastosPorCategoria;

  ResumoFinanceiro({
    required this.totalReceitas,
    required this.totalDespesas,
    required this.gastosPorCategoria,
  });

  /// O saldo pode ser negativo.
  double get saldo => totalReceitas - totalDespesas;
}
