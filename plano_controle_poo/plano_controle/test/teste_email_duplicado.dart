import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/repositories/usuario_repository.dart';
import 'package:plano_controle/services/usuario_service.dart';
import 'package:plano_controle/services/senha_service.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final repository = UsuarioRepository(conexao);
    final service = UsuarioService(repository, SenhaService());

    final usuarios = await repository.listar();

    final usuarioExistente = usuarios.firstWhere(
      (usuario) => usuario.email != null && usuario.email!.isNotEmpty,
    );

    try {
      await service.cadastrarUsuario(
        nome: 'Teste de Duplicidade',
        email: usuarioExistente.email!,
        senha: 'Teste123@',
        setor: 'Teste',
        tipoAcesso: 'Teste',
      );

      print('ERRO: o sistema permitiu e-mail duplicado.');
    } on ArgumentError catch (e) {
      print('E-mail duplicado rejeitado: true');
      print('Motivo: ${e.message}');
    }
  } finally {
    await conexao.close();
  }
}
