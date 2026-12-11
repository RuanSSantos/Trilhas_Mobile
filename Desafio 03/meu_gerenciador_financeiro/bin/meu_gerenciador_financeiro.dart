import 'package:meu_gerenciador_financeiro/meu_gerenciador_financeiro.dart';

Future<void> main() async {
  final gerenciador = GerenciadorFinanceiro();
  await MenuTerminal(gerenciador).executar();
}
