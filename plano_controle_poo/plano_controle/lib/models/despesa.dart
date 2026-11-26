class Despesa {
  final int? id;
  final String? descricao;
  final double valorTotal;
  final DateTime dataDespesa;
  final DateTime? dataVencimento;
  final String? status;
  final String? situacao;
  final String? observacao;
  final int idUsuario;
  final String? categoriaDespesa;

  Despesa({
    this.id,
    this.descricao,
    required this.valorTotal,
    required this.dataDespesa,
    this.dataVencimento,
    this.status,
    this.situacao,
    this.observacao,
    required this.idUsuario,
    this.categoriaDespesa,
  });
}
