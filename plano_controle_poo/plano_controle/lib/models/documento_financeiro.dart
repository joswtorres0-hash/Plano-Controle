
abstract class DocumentoFinanceiro {
  String get titulo;
  String get tipoDocumento;
  String get rotuloPessoa;
  String get rotuloForma;
  String get rotuloValor;
  bool get ehRecebimento;
}

class ReciboRecebimento extends DocumentoFinanceiro {
  @override
  String get titulo => 'RECIBO DE RECEBIMENTO';

  @override
  String get tipoDocumento => 'Recibo de recebimento';

  @override
  String get rotuloPessoa => 'Cliente';

  @override
  String get rotuloForma => 'Forma de recebimento';

  @override
  String get rotuloValor => 'VALOR RECEBIDO';

  @override
  bool get ehRecebimento => true;
}

class ComprovantePagamento extends DocumentoFinanceiro {
  @override
  String get titulo => 'COMPROVANTE DE PAGAMENTO';

  @override
  String get tipoDocumento => 'Comprovante de pagamento';

  @override
  String get rotuloPessoa => 'Categoria da despesa';

  @override
  String get rotuloForma => 'Forma de pagamento';

  @override
  String get rotuloValor => 'VALOR PAGO';

  @override
  bool get ehRecebimento => false;
}
