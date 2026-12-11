/// Tipo de uma movimentação financeira.
enum TipoMovimentacao {
  receita('Receita'),
  despesa('Despesa');

  const TipoMovimentacao(this.rotulo);

  /// Texto exibido no terminal.
  final String rotulo;
}
