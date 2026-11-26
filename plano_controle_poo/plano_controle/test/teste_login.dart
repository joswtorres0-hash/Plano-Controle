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

    final usuarios = await usuarioRepository.listar();

    final usuarioTeste = usuarios.firstWhere(
      (usuario) => usuario.nome == 'Usuario Teste',
    );

    final emailTeste = usuarioTeste.email!;

    final loginCorreto = await usuarioService.fazerLogin(
      email: emailTeste,
      senha: 'Teste123@',
    );

    print('Login correto: ${loginCorreto != null}');

    final loginIncorreto = await usuarioService.fazerLogin(
      email: emailTeste,
      senha: 'SenhaErrada123',
    );

    print('Senha incorreta rejeitada: ${loginIncorreto == null}');

    final usuarioInexistente = await usuarioService.fazerLogin(
      email: 'naoexiste@exemplo.com',
      senha: 'Teste123@',
    );

    print('UsuÃ¡rio inexistente rejeitado: ${usuarioInexistente == null}');
  } finally {
    await conexao.close();
  }
}
