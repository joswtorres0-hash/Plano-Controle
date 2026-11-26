import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/repositories/usuario_repository.dart';
import 'package:plano_controle/services/usuario_service.dart';
import 'package:plano_controle/services/senha_service.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final usuarioRepository = UsuarioRepository(conexao);
    final senhaService = SenhaService();

    final usuarioService = UsuarioService(usuarioRepository, senhaService);

    final id = await usuarioService.cadastrarUsuario(
      nome: 'Usuario Teste',
      email: 'teste_${DateTime.now().microsecondsSinceEpoch}@exemplo.com',
      senha: 'Teste123@',
      setor: 'Despesas',
      tipoAcesso: 'Teste',
    );

    print('Usuário cadastrado com sucesso!');
    print('ID do novo usuário: $id');

    final usuarios = await usuarioRepository.listar();

    final usuarioCadastrado = usuarios.firstWhere(
      (usuario) => usuario.id == id,
    );

    print(
      'Senha armazenada como bcrypt: '
      '${usuarioCadastrado.senhaHash.startsWith(r"$2")}',
    );

    print(
      'Senha original validada: '
      '${senhaService.verificarSenha("Teste123@", usuarioCadastrado.senhaHash)}',
    );
  } finally {
    await conexao.close();
  }
}
