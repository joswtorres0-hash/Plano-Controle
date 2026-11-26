import 'package:plano_controle/services/senha_service.dart';

void main() {
  final senhaService = SenhaService();

  final senha = 'Teste123@';

  final hash = senhaService.gerarHash(senha);

  final senhaCorreta = senhaService.verificarSenha(senha, hash);

  final senhaIncorreta = senhaService.verificarSenha('SenhaErrada', hash);

  print('Hash gerado com sucesso: ${hash.isNotEmpty}');
  print('Senha correta aceita: $senhaCorreta');
  print('Senha incorreta rejeitada: ${!senhaIncorreta}');
}
