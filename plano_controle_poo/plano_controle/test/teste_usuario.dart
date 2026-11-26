import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/repositories/usuario_repository.dart';

Future<void> main() async {
  final conexao = await Conexao().abrir();

  try {
    final repository = UsuarioRepository(conexao);

    final usuarios = await repository.listar();

    for (final usuario in usuarios) {
      print('---------------------------');
      print('ID: ${usuario.id}');
      print('Nome: ${usuario.nome}');
      print('Email: ${usuario.email}');
      print('Setor: ${usuario.setor}');
      print('Tipo de acesso: ${usuario.tipoAcesso}');
    }

    print('---------------------------');
    print('Total de usuÃ¡rios: ${usuarios.length}');
  } finally {
    await conexao.close();
  }
}
