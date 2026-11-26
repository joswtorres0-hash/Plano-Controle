import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/models/pagamento.dart';
import 'package:plano_controle/repositories/pagamento_repository.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final repository = PagamentoRepository(conexao);

    final pagamento = Pagamento(
      despesaId: 3,
      dataPagamento: DateTime.now(),
      valorPago: 10.00,
      formaPagamento: 'Pix',
      observacoes: 'Teste de pagamento excedente',
    );

    try {
      await repository.cadastrarParaDespesa(pagamento);

      print('ERRO: O pagamento foi aceito indevidamente!');
    } catch (e) {
      print('Pagamento bloqueado corretamente!');
      print('Motivo: $e');
    }
  } finally {
    await conexao.close();
  }
}
