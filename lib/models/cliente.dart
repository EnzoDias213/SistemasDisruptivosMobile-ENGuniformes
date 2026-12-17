class Cliente {
  final int? id;
  final String nome;
  final String cpf; // Corresponde ao getCpf() do Java -> JSON "cpf"
  final String telefone;
  final String? email;
  final String? endereco;
  final String? observacoesMedidas; // Corresponde ao getObservacoesMedidas() -> JSON "observacoesMedidas"

  Cliente({
    this.id,
    required this.nome,
    required this.cpf,
    required this.telefone,
    this.email,
    this.endereco,
    this.observacoesMedidas,
  });

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'],
      nome: json['nome'] ?? '',
      cpf: json['cpf'] ?? '',
      telefone: json['telefone'] ?? '',
      email: json['email'],
      endereco: json['endereco'],
      observacoesMedidas: json['observacoesMedidas'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nome': nome,
      'cpf': cpf,
      'telefone': telefone,
      'email': email,
      'endereco': endereco,
      'observacoesMedidas': observacoesMedidas,
    };
  }
}