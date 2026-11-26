class Documento {
  final int? id;
  final String? tipoDocumento;
  final DateTime? dataEnvio;
  final String? status;
  final String? arquivo;
  final int? idServico;
  final int? idDespesa;

  Documento({
    this.id,
    this.tipoDocumento,
    this.dataEnvio,
    this.status,
    this.arquivo,
    this.idServico,
    this.idDespesa,
  });
}
