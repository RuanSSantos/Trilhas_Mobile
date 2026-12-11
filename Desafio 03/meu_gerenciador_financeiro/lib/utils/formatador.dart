/// Formata um valor em reais com duas casas decimais (ex.: R$ 1.234,56).
String formatarReais(double valor) {
  final fixo = valor.abs().toStringAsFixed(2);
  final partes = fixo.split('.');
  final inteiro = partes[0];

  final buffer = StringBuffer();
  for (var i = 0; i < inteiro.length; i++) {
    final restantes = inteiro.length - i;
    buffer.write(inteiro[i]);
    if (restantes > 1 && restantes % 3 == 1) {
      buffer.write('.');
    }
  }

  final negativo = valor < 0 && fixo != '0.00';
  return '${negativo ? '-' : ''}R\$ ${buffer.toString()},${partes[1]}';
}

/// Formata um percentual com uma casa decimal (ex.: 62,1%).
String formatarPercentual(double valor) =>
    '${valor.toStringAsFixed(1).replaceAll('.', ',')}%';

/// Corta textos longos para caber nas colunas da tabela.
String abreviar(String texto, int limite) {
  if (texto.length <= limite) return texto;
  return '${texto.substring(0, limite - 3)}...';
}
