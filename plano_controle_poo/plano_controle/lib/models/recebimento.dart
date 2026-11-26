class Recebimento {
  final int? id;
  final int idServico;
  final DateTime? dataRecebimento;
  final double valorRecebido;
  final String? formaRecebimento;
  final String? observacoes;

  Recebimento({
    this.id,
    required this.idServico,
    this.dataRecebimento,
    required this.valorRecebido,
    this.formaRecebimento,
    this.observacoes,
  });
}
