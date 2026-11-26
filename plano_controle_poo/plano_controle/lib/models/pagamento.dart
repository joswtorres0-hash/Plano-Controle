class Pagamento {
  final int? id;
  final int despesaId;
  final DateTime? dataPagamento;
  final double? valorPago;
  final String? formaPagamento;
  final String? observacoes;

  Pagamento({
    this.id,
    required this.despesaId,
    this.dataPagamento,
    this.valorPago,
    this.formaPagamento,
    this.observacoes,
  });
}
