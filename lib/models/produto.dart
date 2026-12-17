class Produto {
  final int? id;
  final String nome;
  final String? descricao;
  final double preco;
  final String? imagem; // Adicionado aqui

  Produto({
    this.id,
    required this.nome,
    this.descricao,
    required this.preco,
    this.imagem,
  });

  factory Produto.fromJson(Map<String, dynamic> json) {
    return Produto(
      id: json['id'],
      nome: json['nome'] ?? '',
      descricao: json['descricao'],
      preco: (json['preco'] as num).toDouble(),
      imagem: json['imagem'], // Mapeado do JSON
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
      'descricao': descricao,
      'preco': preco,
      'imagem': imagem, // Enviado para o backend
    };
  }
}