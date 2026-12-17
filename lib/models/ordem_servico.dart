class ItemOs {
  final int? id;
  final int produtoId;
  final int quantidade;
  final double valorUnitario;
  final String? medidas;

  ItemOs({
    this.id,
    required this.produtoId,
    required this.quantidade,
    required this.valorUnitario,
    this.medidas,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'produto': {'id': produtoId},
      'quantidade': quantidade,
      'valorUnitario': valorUnitario,
      'medidas': medidas,
    };
  }

  factory ItemOs.fromJson(Map<String, dynamic> json) {
    return ItemOs(
      id: json['id'],
      produtoId: json['produto'] != null ? json['produto']['id'] : 0,
      quantidade: json['quantidade'] ?? 1,
      valorUnitario: ((json['valorUnitario'] ?? 0.0) as num).toDouble(),
      medidas: json['medidas'],
    );
  }
}

class OrdemServico {
  final int? id;
  final String codigoRastreio;
  final int idCliente;
  final int idAtendente;
  final String statusOs;
  final double valorTotal;
  final double desconto;
  final String? observacoes;
  final List<ItemOs> itens;

  OrdemServico({
    this.id,
    required this.codigoRastreio,
    required this.idCliente,
    required this.idAtendente,
    required this.statusOs,
    required this.valorTotal,
    required this.desconto,
    this.observacoes,
    this.itens = const [],
  });

  factory OrdemServico.fromJson(Map<String, dynamic> json) {
    var itensList = json['itens'] as List? ?? [];
    List<ItemOs> itensParsed = itensList.map((i) => ItemOs.fromJson(i)).toList();

    return OrdemServico(
      id: json['id'] ?? json['idOs'],
      codigoRastreio: json['codigoRastreio'] ?? json['codigo'] ?? 'Sem Código',
      idCliente: json['idCliente'] ?? (json['cliente'] != null ? json['cliente']['id'] : 0),
      idAtendente: json['idAtendente'] ?? (json['atendente'] != null ? json['atendente']['id'] : 1),
      statusOs: json['statusOs'] ?? json['status'] ?? 'EM_ABERTO',
      valorTotal: ((json['valorTotal'] ?? json['valor'] ?? 0.0) as num).toDouble(),
      desconto: ((json['desconto'] ?? 0.0) as num).toDouble(),
      observacoes: json['observacoes'] ?? json['descricao'],
      itens: itensParsed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'codigoRastreio': codigoRastreio,
      'codigo': codigoRastreio,
      'cliente': {'id': idCliente},
      'atendente': {'id': idAtendente},
      'status': statusOs,
      'statusOs': statusOs,
      'valorTotal': valorTotal,
      'valor': valorTotal,
      'desconto': desconto,
      'descricao': observacoes ?? 'Ordem de Serviço gerada pelo sistema',
      'observacoes': observacoes,
      'itens': itens.map((i) => i.toJson()).toList(),
    };
  }
}