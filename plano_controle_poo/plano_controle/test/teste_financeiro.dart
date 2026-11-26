import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/repositories/despesa_repository.dart';
import 'package:plano_controle/repositories/pagamento_repository.dart';
import 'package:plano_controle/services/despesa_service.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final despesaRepository = DespesaRepository(conexao);
    final pagamentoRepository = PagamentoRepository(conexao);
    final despesaService = DespesaService();

    final despesas = await despesaRepository.listar();

    for (final despesa in despesas) {
      final resumo = await despesaService.obterResumoFinanceiro(
        despesa,
        pagamentoRepository,
      );

      print('---------------------------');
      print('Despesa: ${despesa.id}');
      print('Descrição: ${despesa.descricao}');
      print('Valor total: R\$ ${resumo['valorDespesa']}');
      print('Total pago: R\$ ${resumo['totalPago']}');
      print('Saldo restante: R\$ ${resumo['saldoRestante']}');
      print('Situação: ${resumo['situacao']}');
    }
  } finally {
    await conexao.close();
  }
}
