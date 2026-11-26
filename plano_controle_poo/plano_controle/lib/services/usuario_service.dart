import '../models/usuario.dart';
import '../repositories/usuario_repository.dart';
import 'senha_service.dart';

class UsuarioService {
  final UsuarioRepository usuarioRepository;
  final SenhaService senhaService;

  UsuarioService(this.usuarioRepository, this.senhaService);

  Future<int> cadastrarUsuario({
    required String nome,
    required String email,
    required String senha,
    required String setor,
    required String tipoAcesso,
  }) async {
    if (nome.trim().isEmpty) {
      throw ArgumentError('O nome não pode estar vazio.');
    }

    if (email.trim().isEmpty) {
      throw ArgumentError('O e-mail não pode estar vazio.');
    }

    if (senha.length < 8) {
      throw ArgumentError('A senha deve ter pelo menos 8 caracteres.');
    }

    final emailNormalizado = email.trim().toLowerCase();

    final usuarioExistente = await usuarioRepository.buscarPorEmail(
      emailNormalizado,
    );

    if (usuarioExistente != null) {
      throw ArgumentError('Este e-mail já está cadastrado.');
    }

    final hash = senhaService.gerarHash(senha);

    final usuario = Usuario(
      nome: nome.trim(),
      email: emailNormalizado,
      senhaHash: hash,
      setor: setor,
      tipoAcesso: tipoAcesso,
    );

    return await usuarioRepository.cadastrar(usuario);
  }

  Future<Usuario?> fazerLogin({
    required String email,
    required String senha,
  }) async {
    if (email.trim().isEmpty || senha.isEmpty) {
      return null;
    }

    final usuario = await usuarioRepository.buscarPorEmail(
      email.trim().toLowerCase(),
    );

    if (usuario == null) {
      return null;
    }

    final senhaCorreta = senhaService.verificarSenha(senha, usuario.senhaHash);

    if (!senhaCorreta) {
      return null;
    }

    return usuario;
  }
}
