import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/repositories/documento_repository.dart';
import 'package:plano_controle/services/documento_service.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final repository = DocumentoRepository(conexao);
    final service = DocumentoService(conexao, repository);

    print('Iniciando regeneração dos documentos...\n');

    final recibo121 = await service.regenerarReciboRecebimento(
      idRecebimento: 121,
      idDocumento: 107,
    );
    print('Recibo 121 atualizado: $recibo121');

    final recibo122 = await service.regenerarReciboRecebimento(
      idRecebimento: 122,
      idDocumento: 108,
    );
    print('Recibo 122 atualizado: $recibo122');

    final comprovante111 = await service.regenerarComprovantePagamento(
      idPagamento: 111,
      idDocumento: 109,
    );
    print('Comprovante 111 atualizado: $comprovante111');

    print('\nTodos os documentos foram regenerados.');
  } catch (erro) {
    print('\nErro durante a regeneração: $erro');
  } finally {
    await conexao.close();
  }
}
