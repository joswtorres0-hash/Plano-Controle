import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/repositories/documento_repository.dart';
import 'package:plano_controle/services/documento_service.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final documentoRepository = DocumentoRepository(conexao);
    final documentoService = DocumentoService(conexao, documentoRepository);

    for (final id in [121, 122]) {
      final caminho = 'documentos/recibo_de_recebimento_$id.pdf';

      final existente = await conexao.query(
        'SELECT id_documento FROM documentos WHERE arquivo = ?',
        [caminho],
      );

      if (existente.isNotEmpty) {
        print('Recibo $id já está registrado.');
        continue;
      }

      try {
        final arquivo = await documentoService.gerarReciboRecebimento(id);

        print('Recibo $id recuperado com sucesso: $arquivo');
      } catch (e) {
        print('Erro ao recuperar recibo $id: $e');
      }
    }
  } finally {
    await conexao.close();
  }
}
