class Usuario {
  final int? id;
  final String nome;
  final String? email;
  final String senhaHash;
  final String setor;
  final String tipoAcesso;

  Usuario({
    this.id,
    required this.nome,
    this.email,
    required this.senhaHash,
    required this.setor,
    required this.tipoAcesso,
  });
}
