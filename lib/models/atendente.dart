class Atendente {
  final int id;
  final String nome;
  final String? email;
  final String? telefone;

  Atendente({
    required this.id,
    required this.nome,
    this.email,
    this.telefone,
  });

  factory Atendente.fromJson(Map<String, dynamic> json) {
    return Atendente(
      id: json['id'] ?? 0,
      nome: json['nome'] ?? '',
      email: json['email'],
      telefone: json['telefone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'email': email,
      'telefone': telefone,
    };
  }
}