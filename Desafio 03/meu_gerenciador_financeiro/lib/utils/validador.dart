import '../services/validacao_exception.dart';

/// Funções que convertem e validam o texto digitado pelo usuário.
class Validador {
  Validador._();

  /// Exige texto não vazio (ignorando espaços).
  static String textoObrigatorio(String entrada, String campo) {
    final texto = entrada.trim();
    if (texto.isEmpty) {
      throw ValidacaoException('$campo não pode ser vazio(a).');
    }
    return texto;
  }

  /// Converte para um valor numérico positivo e finito.
  /// Aceita "150.75", "150,75" e "1.234,56".
  static double valorPositivo(String entrada) {
    var texto = entrada.replaceAll(RegExp(r'\s'), '').replaceAll('R\$', '');
    if (texto.isEmpty) {
      throw ValidacaoException('Informe um valor.');
    }

    // Formato brasileiro: ponto separa milhar e vírgula separa decimais.
    if (texto.contains(',')) {
      texto = texto.replaceAll('.', '').replaceAll(',', '.');
    }

    // Aceita só dígitos com ponto decimal opcional (rejeita letras, NaN, 1e3...).
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(texto)) {
      throw ValidacaoException(
        'Valor inválido. Digite apenas números (ex.: 150,75).',
      );
    }

    final valor = double.tryParse(texto);
    if (valor == null || !valor.isFinite) {
      throw ValidacaoException('Valor inválido ou grande demais.');
    }

    final arredondado = (valor * 100).round() / 100;
    if (arredondado <= 0) {
      throw ValidacaoException('O valor deve ser maior que zero.');
    }
    return arredondado;
  }

  /// Converte para um identificador inteiro positivo.
  static int identificador(String entrada) {
    final id = int.tryParse(entrada.trim());
    if (id == null || id <= 0) {
      throw ValidacaoException('ID inválido. Digite um número inteiro positivo.');
    }
    return id;
  }
}
