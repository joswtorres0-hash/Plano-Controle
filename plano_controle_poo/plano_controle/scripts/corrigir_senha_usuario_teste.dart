import 'dart:io';

import 'package:plano_controle/database/conexao.dart';
import 'package:plano_controle/services/senha_service.dart';

Future<void> main() async {
  stdout.write('Digite a nova senha do usuário: ');
  final senha = stdin.readLineSync();

  if (senha == null || senha.length < 8) {
    print('A senha precisa ter pelo menos 8 caracteres.');
    return;
  }

  final senhaService = SenhaService();
  final hash = senhaService.gerarHash(senha);

  final conexao = await Conexao().abrir();

  try {
    final resultado = await conexao.query(
      '''
      UPDATE usuario
      SET senha_hash = ?
      WHERE `idUsuário` = ?
      ''',
      [hash, 2],
    );

    if (resultado.affectedRows == 1) {
      print('Senha atualizada com sucesso!');
    } else {
      print('Nenhum usuário foi atualizado.');
    }
  } finally {
    await conexao.close();
  }
}
