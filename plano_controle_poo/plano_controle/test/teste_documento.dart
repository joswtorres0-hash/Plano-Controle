import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/repositories/documento_repository.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final repository = DocumentoRepository(conexao);

    final documentos = await repository.listar();

    for (final documento in documentos) {
      print('---------------------------');
      print('Documento: ${documento.id}');
      print('Tipo: ${documento.tipoDocumento}');
      print('Data de envio: ${documento.dataEnvio}');
      print('Status: ${documento.status}');
      print('Arquivo: ${documento.arquivo}');
      print('ID do servico: ${documento.idServico}');
      print('ID da despesa: ${documento.idDespesa}');
    }

    print('Total de documentos: ${documentos.length}');
  } finally {
    await conexao.close();
  }
}
