import 'package:bcrypt/bcrypt.dart';

class SenhaService {
  String gerarHash(String senha) {
    if (senha.isEmpty) {
      throw ArgumentError('A senha não pode estar vazia.');
    }

    final salt = BCrypt.gensalt(logRounds: 12);

    return BCrypt.hashpw(senha, salt);
  }

  bool verificarSenha(String senha, String hash) {
    return BCrypt.checkpw(senha, hash);
  }
}
