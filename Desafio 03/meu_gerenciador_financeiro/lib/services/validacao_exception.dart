/// Erro de validação de dados ou de regra de negócio (mensagem pronta para o usuário).
class ValidacaoException implements Exception {
  final String mensagem;

  ValidacaoException(this.mensagem);

  @override
  String toString() => 'ValidacaoException: $mensagem';
}
