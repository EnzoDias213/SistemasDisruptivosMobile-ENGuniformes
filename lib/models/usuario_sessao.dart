class UsuarioSessao {
  final int id;
  final String nome;
  final String email;
  final String perfil;

  const UsuarioSessao({
    required this.id,
    required this.nome,
    required this.email,
    required this.perfil,
  });

  factory UsuarioSessao.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'] ?? json['idUsuario'] ?? json['id_usuario'];
    final int parsedId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? 0;

    return UsuarioSessao(
      id: parsedId,
      nome: (json['nome'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      perfil: (json['perfil'] ?? '').toString().toUpperCase(),
    );
  }

  bool get isStaff =>
      perfil == 'ADMIN' ||
      perfil == 'ATENDENTE' ||
      perfil == 'COSTUREIRA' ||
      perfil == 'ALFAIATE';
}