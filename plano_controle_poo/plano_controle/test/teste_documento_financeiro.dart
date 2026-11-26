import 'package:plano_controle/models/documento_financeiro.dart';
import 'package:test/test.dart';

void main() {
  group('Documentos financeiros', () {
    test('recibo define as características de um recebimento', () {
      final DocumentoFinanceiro documento = ReciboRecebimento();

      expect(documento.titulo, 'RECIBO DE RECEBIMENTO');
      expect(documento.tipoDocumento, 'Recibo de recebimento');
      expect(documento.rotuloPessoa, 'Cliente');
      expect(documento.rotuloForma, 'Forma de recebimento');
      expect(documento.rotuloValor, 'VALOR RECEBIDO');
      expect(documento.ehRecebimento, isTrue);
    });

    test('comprovante define as características de um pagamento', () {
      final DocumentoFinanceiro documento = ComprovantePagamento();

      expect(documento.titulo, 'COMPROVANTE DE PAGAMENTO');
      expect(documento.tipoDocumento, 'Comprovante de pagamento');
      expect(documento.rotuloPessoa, 'Categoria da despesa');
      expect(documento.rotuloForma, 'Forma de pagamento');
      expect(documento.rotuloValor, 'VALOR PAGO');
      expect(documento.ehRecebimento, isFalse);
    });
  });
}
