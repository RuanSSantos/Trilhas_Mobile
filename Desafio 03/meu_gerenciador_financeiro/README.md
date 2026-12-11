# Meu Gerenciador Financeiro

Desafio 3 — Trilha de Desenvolvimento Mobile (Trilhas, 3ª edição · Mais Robotic)

Integrante: Ruan da Silva Santos

## Descrição

Gerenciador financeiro de terminal feito em Dart. Permite registrar receitas e
despesas, consultar e filtrar as movimentações, removê-las e acompanhar o saldo, com
um resumo dos gastos por categoria.

## Funcionalidades

- Mensagem de boas-vindas e menu interativo (leitura com `stdin.readLineSync()`).
- Cadastro de receitas e despesas (ID único, descrição, valor, tipo e categoria).
- Listagem de todas as movimentações em formato de tabela.
- Filtro por tipo (receita/despesa) e por categoria.
- Remoção por ID, com atualização imediata dos totais.
- Resumo financeiro assíncrono (`Future`, `async`, `await`, `Future.delayed`) com
  mensagem de carregamento: total de receitas, total de despesas, saldo (pode ser
  negativo) e gastos por categoria, com percentual.
- Opção 8 para carregar dados fictícios e facilitar os testes e o vídeo.
- Validações com `try/catch`: valores apenas numéricos, positivos e finitos;
  descrição e categoria não vazias; opções inválidas e IDs inexistentes tratados
  sem encerrar o programa. Valores exibidos em reais com duas casas decimais.


## Estrutura

```
bin/meu_gerenciador_financeiro.dart      # ponto de entrada (main)
lib/models/                              # Movimentacao, TipoMovimentacao, ResumoFinanceiro
lib/services/                            # GerenciadorFinanceiro, ValidacaoException
lib/utils/                               # formatação em reais e validação de entradas
lib/interface/menu_terminal.dart         # menu e telas do terminal
lib/dados_ficticios.dart                 # dados de exemplo
test/                                    # testes automatizados
```

## Como executar

Pré-requisito: Dart Instalado

```bash
cd meu_gerenciador_financeiro
dart pub get
dart run
```

Para rodar os testes automatizados: `dart test`

## Uso de IA


Por ser um projeto um pouco mais complicado, decidi fazer ele junto ao claude. Peguei algumas informações iniciais das aulas gravadas e pedi para o claude me montar um passo a passo de como realizar o projeto e de onde eu deveria começar para eu não me perder.
Boa parte do Lib foi feito a mão e revisado pelo claude quando acontecia algum erro do qual deixava passar, seja de sintaxe ou por dependencias.
a parte de teste foi feita pelo claude para confirmar se tudo estava correto durante o desenvolvimento.
Pedi ao claude para fazer uma lista que são so "Dados Fictícios" apenas para facilitar o teste do codigo e como pedido. 

