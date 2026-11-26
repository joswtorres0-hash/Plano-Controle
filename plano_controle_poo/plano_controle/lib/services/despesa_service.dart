import '../models/despesa.dart';
import '../repositories/pagamento_repository.dart';

class DespesaService {
  int converterParaCentavos(double valor) {
    return (valor * 100).round();
  }

  double calcularTotalPago(List<double> pagamentos) {
    final totalCentavos = pagamentos.fold<int>(
      0,
      (total, pagamento) => total + converterParaCentavos(pagamento),
    );

    return totalCentavos / 100;
  }

  double calcularSaldoRestante(double valorDespesa, double totalPago) {
    final valorCentavos = converterParaCentavos(valorDespesa);
    final pagoCentavos = converterParaCentavos(totalPago);

    return (valorCentavos - pagoCentavos) / 100;
  }

  String calcularSituacaoPagamento(double valorDespesa, double totalPago) {
    final valorCentavos = converterParaCentavos(valorDespesa);
    final pagoCentavos = converterParaCentavos(totalPago);

    if (pagoCentavos > valorCentavos) {
      return 'Pagamento Excedente';
    }

    if (pagoCentavos == valorCentavos) {
      return 'Pagamento Realizado';
    }

    if (pagoCentavos > 0) {
      return 'Pagamento Parcial';
    }

    return 'Aguardando Pagamento';
  }

  Future<Map<String, dynamic>> obterResumoFinanceiro(
    Despesa despesa,
    PagamentoRepository pagamentoRepository,
  ) async {
    if (despesa.id == null) {
      throw Exception('A despesa precisa estar cadastrada.');
    }

    final pagamentos = await pagamentoRepository.listarPorDespesa(despesa.id!);

    final valores = pagamentos
        .map((pagamento) => pagamento.valorPago ?? 0.0)
        .toList();

    final totalPago = calcularTotalPago(valores);
    final saldoRestante = calcularSaldoRestante(despesa.valorTotal, totalPago);
    final situacao = calcularSituacaoPagamento(despesa.valorTotal, totalPago);

    return {
      'valorDespesa': despesa.valorTotal,
      'totalPago': totalPago,
      'saldoRestante': saldoRestante,
      'situacao': situacao,
    };
  }
}
