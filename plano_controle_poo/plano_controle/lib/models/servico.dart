class Servico {
  final int? id;
  final String cliente;
  final String? descricao;
  final DateTime? dataServico;
  final double valorTotal;
  final DateTime? dataVencimento;
  final String? status;
  final String? observacao;

  Servico({
    this.id,
    required this.cliente,
    this.descricao,
    this.dataServico,
    required this.valorTotal,
    this.dataVencimento,
    this.status,
    this.observacao,
  });
}
