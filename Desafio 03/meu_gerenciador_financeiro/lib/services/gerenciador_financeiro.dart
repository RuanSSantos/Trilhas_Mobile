import '../models/movimentacao.dart';
import '../models/resumo_financeiro.dart';
import '../models/tipo_movimentacao.dart';
import 'validacao_exception.dart';

/// Serviço com as regras financeiras. Guarda tudo em memória.
class GerenciadorFinanceiro {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  /// Cópia somente leitura das movimentações registradas.
  List<Movimentacao> get movimentacoes => List.unmodifiable(_movimentacoes);

  bool get estaVazio => _movimentacoes.isEmpty;

  /// Padroniza a categoria: sem espaços extras e com a primeira letra maiúscula,
  /// para que "alimentação" e "Alimentação" sejam agrupadas juntas.
  static String normalizarCategoria(String categoria) {
    final texto = categoria.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (texto.isEmpty) return '';
    return texto[0].toUpperCase() + texto.substring(1).toLowerCase();
  }

  /// Registra uma movimentação com identificador único e sequencial.
  Movimentacao adicionar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    final descricaoLimpa = descricao.trim();
    final categoriaLimpa = normalizarCategoria(categoria);

    if (descricaoLimpa.isEmpty) {
      throw ValidacaoException('A descrição não pode ser vazia.');
    }
    if (categoriaLimpa.isEmpty) {
      throw ValidacaoException('A categoria não pode ser vazia.');
    }
    if (!valor.isFinite || valor <= 0) {
      throw ValidacaoException(
        'O valor deve ser um número positivo e finito.',
      );
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricaoLimpa,
      valor: valor,
      tipo: tipo,
      categoria: categoriaLimpa,
    );
    _movimentacoes.add(movimentacao);
    return movimentacao;
  }

  List<Movimentacao> filtrarPorTipo(TipoMovimentacao tipo) =>
      _movimentacoes.where((m) => m.tipo == tipo).toList();

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    final alvo = normalizarCategoria(categoria);
    return _movimentacoes.where((m) => m.categoria == alvo).toList();
  }

  /// Remove pelo identificador. Lança [ValidacaoException] se não existir.
  Movimentacao remover(int id) {
    final indice = _movimentacoes.indexWhere((m) => m.id == id);
    if (indice == -1) {
      throw ValidacaoException('Não existe movimentação com o ID $id.');
    }
    return _movimentacoes.removeAt(indice);
  }

  double get totalReceitas => _movimentacoes
      .where((m) => m.ehReceita)
      .fold(0.0, (soma, m) => soma + m.valor);

  double get totalDespesas => _movimentacoes
      .where((m) => m.ehDespesa)
      .fold(0.0, (soma, m) => soma + m.valor);

  double get saldo => totalReceitas - totalDespesas;

  /// Agrupa as despesas por categoria (categoria -> total gasto).
  Map<String, double> gastosPorCategoria() {
    final mapa = <String, double>{};
    for (final m in _movimentacoes) {
      if (m.ehDespesa) {
        mapa[m.categoria] = (mapa[m.categoria] ?? 0) + m.valor;
      }
    }
    return mapa;
  }

  /// Calcula o resumo de forma assíncrona, simulando um carregamento.
  Future<ResumoFinanceiro> gerarResumo() async {
    await Future.delayed(const Duration(seconds: 2));
    return ResumoFinanceiro(
      totalReceitas: totalReceitas,
      totalDespesas: totalDespesas,
      gastosPorCategoria: gastosPorCategoria(),
    );
  }
}
