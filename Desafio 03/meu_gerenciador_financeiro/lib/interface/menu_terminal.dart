import 'dart:convert';
import 'dart:io';

import '../dados_ficticios.dart';
import '../models/movimentacao.dart';
import '../models/tipo_movimentacao.dart';
import '../services/gerenciador_financeiro.dart';
import '../services/validacao_exception.dart';
import '../utils/formatador.dart';
import '../utils/validador.dart';

/// Interface de terminal: menu interativo do gerenciador financeiro.
class MenuTerminal {
  final GerenciadorFinanceiro _servico;

  MenuTerminal(this._servico);

  static const String _nome = 'MEU GERENCIADOR FINANCEIRO';
  static const String _linha = '==================================================';

  Future<void> executar() async {
    _exibirBoasVindas();

    var executando = true;
    while (executando) {
      _exibirMenu();
      final opcao = _lerLinha('Escolha uma opção: ');

      // readLineSync devolve null quando a entrada termina (Ctrl+D / pipe).
      if (opcao == null) {
        print('\nEntrada encerrada. Até logo!');
        break;
      }

      try {
        switch (opcao.trim()) {
          case '1':
            _cadastrar(TipoMovimentacao.receita);
          case '2':
            _cadastrar(TipoMovimentacao.despesa);
          case '3':
            _listar();
          case '4':
            _filtrarPorTipo();
          case '5':
            _filtrarPorCategoria();
          case '6':
            _remover();
          case '7':
            await _mostrarResumo();
          case '8':
            _carregarExemplos();
          case '0':
            executando = false;
            print('\nObrigado por usar o $_nome. Até a próxima!');
          default:
            print('\nOpção inválida. Escolha um número do menu.');
        }
      } on ValidacaoException catch (e) {
        print('\nErro: ${e.mensagem}');
      } catch (e) {
        print('\nOcorreu um erro inesperado: $e');
      }
    }
  }

  // ---------------------------------------------------------------- Entrada

  String? _lerLinha(String mensagem) {
    stdout.write(mensagem);
    return stdin.readLineSync(encoding: utf8);
  }

  /// Repete a pergunta até a resposta passar na validação.
  T _lerValidado<T>(String mensagem, T Function(String) conversor) {
    while (true) {
      final texto = _lerLinha(mensagem);
      if (texto == null) {
        throw ValidacaoException('Entrada encerrada.');
      }
      try {
        return conversor(texto);
      } on ValidacaoException catch (e) {
        print('  ! ${e.mensagem}');
      }
    }
  }

  // ------------------------------------------------------------------- Menu

  void _exibirBoasVindas() {
    print(_linha);
    print('  $_nome');
    print('  Bem-vindo(a)! Controle suas receitas e despesas');
    print('  de forma simples, direto do terminal.');
    print(_linha);
  }

  void _exibirMenu() {
    print('\n------------------- MENU -------------------');
    print('  1 - Cadastrar receita');
    print('  2 - Cadastrar despesa');
    print('  3 - Listar movimentações');
    print('  4 - Filtrar por tipo (receita/despesa)');
    print('  5 - Filtrar por categoria');
    print('  6 - Remover movimentação');
    print('  7 - Resumo financeiro');
    print('  8 - Carregar dados fictícios (teste)');
    print('  0 - Sair');
    print('--------------------------------------------');
  }

  // ------------------------------------------------------------------ Ações

  void _cadastrar(TipoMovimentacao tipo) {
    print('\n--- Cadastrar ${tipo.rotulo.toLowerCase()} ---');
    final descricao = _lerValidado(
      'Descrição: ',
      (t) => Validador.textoObrigatorio(t, 'A descrição'),
    );
    final valor = _lerValidado('Valor (R\$): ', Validador.valorPositivo);
    final categoria = _lerValidado(
      'Categoria: ',
      (t) => Validador.textoObrigatorio(t, 'A categoria'),
    );

    final m = _servico.adicionar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );
    print('\n${tipo.rotulo} cadastrada com sucesso! '
        '(ID ${m.id} - ${formatarReais(m.valor)})');
  }

  void _listar() {
    print('\n--- Todas as movimentações ---');
    _imprimirTabela(_servico.movimentacoes);
  }

  void _filtrarPorTipo() {
    print('\n--- Filtrar por tipo ---');
    print('  1 - Receitas');
    print('  2 - Despesas');
    final opcao = _lerLinha('Escolha: ');
    switch (opcao?.trim()) {
      case '1':
        _imprimirTabela(_servico.filtrarPorTipo(TipoMovimentacao.receita));
      case '2':
        _imprimirTabela(_servico.filtrarPorTipo(TipoMovimentacao.despesa));
      default:
        print('\nOpção inválida. Escolha 1 ou 2.');
    }
  }

  void _filtrarPorCategoria() {
    print('\n--- Filtrar por categoria ---');
    final categoria = _lerValidado(
      'Categoria: ',
      (t) => Validador.textoObrigatorio(t, 'A categoria'),
    );
    final resultado = _servico.filtrarPorCategoria(categoria);
    print('\nCategoria: ${GerenciadorFinanceiro.normalizarCategoria(categoria)}');
    _imprimirTabela(resultado);
  }

  void _remover() {
    print('\n--- Remover movimentação ---');
    if (_servico.estaVazio) {
      print('Não há movimentações para remover.');
      return;
    }
    _imprimirTabela(_servico.movimentacoes);

    final id = _lerValidado('\nID da movimentação a remover: ',
        Validador.identificador);
    final removida = _servico.remover(id);
    print('\nRemovida: ${removida.tipo.rotulo} "${removida.descricao}" '
        '(${formatarReais(removida.valor)}).');
    print('Saldo atual: ${formatarReais(_servico.saldo)}');
  }

  Future<void> _mostrarResumo() async {
    print('\nCarregando resumo financeiro...');
    final resumo = await _servico.gerarResumo();

    print('\n$_linha');
    print('               RESUMO FINANCEIRO');
    print(_linha);
    print('Total de receitas : ${formatarReais(resumo.totalReceitas)}');
    print('Total de despesas : ${formatarReais(resumo.totalDespesas)}');
    print('Saldo             : ${formatarReais(resumo.saldo)}');
    print('--------------------------------------------------');
    print('Gastos por categoria:');

    if (resumo.gastosPorCategoria.isEmpty) {
      print('  (nenhuma despesa registrada)');
    } else {
      final ordenadas = resumo.gastosPorCategoria.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final larguraNome =
          ordenadas.map((e) => e.key.length).reduce((a, b) => a > b ? a : b);

      for (final e in ordenadas) {
        final percentual = resumo.totalDespesas > 0
            ? e.value / resumo.totalDespesas * 100
            : 0.0;
        print('  ${e.key.padRight(larguraNome)}  '
            '${formatarReais(e.value).padLeft(14)}  '
            '(${formatarPercentual(percentual)})');
      }
    }
    print(_linha);
  }

  void _carregarExemplos() {
    carregarDadosFicticios(_servico);
    print('\nDados fictícios carregados! Use a opção 3 para listá-los.');
  }

  // ------------------------------------------------------------- Apresentação

  void _imprimirTabela(List<Movimentacao> lista) {
    if (lista.isEmpty) {
      print('Nenhuma movimentação encontrada.');
      return;
    }

    const linha =
        '--------------------------------------------------------------------';
    print(linha);
    print('${'ID'.padRight(4)}'
        '${'Tipo'.padRight(9)}'
        '${'Categoria'.padRight(14)}'
        '${'Descrição'.padRight(26)}'
        'Valor');
    print(linha);
    for (final m in lista) {
      print('${m.id.toString().padRight(4)}'
          '${m.tipo.rotulo.padRight(9)}'
          '${abreviar(m.categoria, 13).padRight(14)}'
          '${abreviar(m.descricao, 25).padRight(26)}'
          '${formatarReais(m.valor)}');
    }
    print(linha);
    print('${lista.length} movimentação(ões) exibida(s).');
  }
}
