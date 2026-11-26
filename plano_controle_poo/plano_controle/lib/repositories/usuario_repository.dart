import 'package:mysql1/mysql1.dart';

import '../models/usuario.dart';

class UsuarioRepository {
  final MySqlConnection conexao;

  UsuarioRepository(this.conexao);

  // Lista todos os usuários cadastrados.
  Future<List<Usuario>> listar() async {
    final resultado = await conexao.query('''
      SELECT
        `idUsuário`,
        nome,
        email,
        senha_hash,
        setor,
        tipo_acesso
      FROM usuario
      ORDER BY `idUsuário` DESC
    ''');

    return resultado.map((linha) {
      return Usuario(
        id: linha['idUsuário'] as int,
        nome: linha['nome'] as String,
        email: linha['email'] as String?,
        senhaHash: linha['senha_hash'] as String,
        setor: linha['setor'] as String,
        tipoAcesso: linha['tipo_acesso'] as String,
      );
    }).toList();
  }

  // Cadastra um novo usuário.
  Future<int> cadastrar(Usuario usuario) async {
    final resultado = await conexao.query(
      '''
      INSERT INTO usuario (
        nome,
        email,
        senha_hash,
        setor,
        tipo_acesso
      )
      VALUES (?, ?, ?, ?, ?)
      ''',
      [
        usuario.nome,
        usuario.email,
        usuario.senhaHash,
        usuario.setor,
        usuario.tipoAcesso,
      ],
    );

    return resultado.insertId!;
  }

  // Busca um usuário pelo e-mail.
  Future<Usuario?> buscarPorEmail(String email) async {
    final resultado = await conexao.query(
      '''
      SELECT
        `idUsuário`,
        nome,
        email,
        senha_hash,
        setor,
        tipo_acesso
      FROM usuario
      WHERE email = ?
      LIMIT 1
      ''',
      [email],
    );

    if (resultado.isEmpty) {
      return null;
    }

    final linha = resultado.first;

    return Usuario(
      id: linha['idUsuário'] as int,
      nome: linha['nome'] as String,
      email: linha['email'] as String?,
      senhaHash: linha['senha_hash'] as String,
      setor: linha['setor'] as String,
      tipoAcesso: linha['tipo_acesso'] as String,
    );
  }

  // Busca um usuário pelo identificador.
  Future<Usuario?> buscarPorId(int id) async {
    final resultado = await conexao.query(
      '''
      SELECT
        `idUsuário`,
        nome,
        email,
        senha_hash,
        setor,
        tipo_acesso
      FROM usuario
      WHERE `idUsuário` = ?
      LIMIT 1
      ''',
      [id],
    );

    if (resultado.isEmpty) {
      return null;
    }

    final linha = resultado.first;

    return Usuario(
      id: linha['idUsuário'] as int,
      nome: linha['nome'] as String,
      email: linha['email'] as String?,
      senhaHash: linha['senha_hash'] as String,
      setor: linha['setor'] as String,
      tipoAcesso: linha['tipo_acesso'] as String,
    );
  }
}
