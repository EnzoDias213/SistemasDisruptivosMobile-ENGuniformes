import 'package:flutter/material.dart';
import '../models/ordem_servico.dart';
import '../models/cliente.dart';
import '../models/atendente.dart';
import '../models/produto.dart';
import '../services/ordem_servico_service.dart';
import '../services/cliente_service.dart';
import '../services/atendente_service.dart';
import '../services/produto_service.dart';

class OrdemServicoFormScreen extends StatefulWidget {
  final OrdemServico? osParaEditar;

  const OrdemServicoFormScreen({super.key, this.osParaEditar});

  @override
  State<OrdemServicoFormScreen> createState() => _OrdemServicoFormScreenState();
}

class _OrdemServicoFormScreenState extends State<OrdemServicoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _osService = OrdemServicoService();
  final _clienteService = ClienteService();
  final _atendenteService = AtendenteService();
  final _produtoService = ProdutoService();

  late TextEditingController _codigoController;
  late TextEditingController _descontoController;
  late TextEditingController _observacoesController;

  int? _clienteIdSelecionado;
  int? _atendenteIdSelecionado;
  
  List<Cliente> _clientes = [];
  List<Atendente> _atendentes = [];
  List<Produto> _produtosDisponiveis = [];
  
  // Lista de itens adicionados nesta OS
  final List<ItemOs> _itensOs = [];

  String _statusSelecionado = 'EM_ABERTO';
  bool _isLoadingDados = true;
  bool _isLoading = false;

  final List<String> _statusList = [
    'EM_ABERTO',
    'AGUARDANDO_APROVACAO',
    'APROVADO',
    'EM_CORTE',
    'EM_COSTURA',
    'PRONTO_PROVA',
    'CONCLUIDO',
    'CANCELADO'
  ];

  @override
  void initState() {
    super.initState();
    final os = widget.osParaEditar;
    _codigoController = TextEditingController(text: os?.codigoRastreio ?? 'OS-2026-');
    _descontoController = TextEditingController(text: os != null ? os.desconto.toString() : '0.0');
    _observacoesController = TextEditingController(text: os?.observacoes ?? '');
    
    if (os != null) {
      _clienteIdSelecionado = os.idCliente;
      _atendenteIdSelecionado = os.idAtendente;
      if (_statusList.contains(os.statusOs)) {
        _statusSelecionado = os.statusOs;
      }
      _itensOs.addAll(os.itens);
    }

    _carregarDadosIniciais();
  }

  Future<void> _carregarDadosIniciais() async {
    try {
      final clientesList = await _clienteService.listarClientes();
      final atendentesList = await _atendenteService.listarAtendentes();
      final produtosList = await _produtoService.listarProdutos();
      
      setState(() {
        _clientes = clientesList;
        _atendentes = atendentesList;
        _produtosDisponiveis = produtosList;
        
        if (_clientes.isNotEmpty && _clienteIdSelecionado == null) {
          _clienteIdSelecionado = _clientes.first.id;
        }
        if (_atendentes.isNotEmpty && _atendenteIdSelecionado == null) {
          _atendenteIdSelecionado = _atendentes.first.id;
        }
        
        _isLoadingDados = false;
      });
    } catch (e) {
      setState(() => _isLoadingDados = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar dados: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  double get _calcularValorTotal {
    double totalItens = _itensOs.fold(0.0, (soma, item) => soma + (item.quantidade * item.valorUnitario));
    double desconto = double.tryParse(_descontoController.text) ?? 0.0;
    return (totalItens - desconto).clamp(0.0, double.infinity);
  }

  void _adicionarItemModal() {
    if (_produtosDisponiveis.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre produtos antes de adicionar itens!'), backgroundColor: Colors.orange),
      );
      return;
    }

    int produtoIdSelecionado = _produtosDisponiveis.first.id!;
    final qtdController = TextEditingController(text: '1');
    final medidasController = TextEditingController();
    double precoUnitario = _produtosDisponiveis.first.preco;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Adicionar Produto à OS'),
          content: StatefulBuilder(
            builder: (context, setModalState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: produtoIdSelecionado,
                    decoration: const InputDecoration(labelText: 'Produto', border: OutlineInputBorder()),
                    items: _produtosDisponiveis.map((p) {
                      return DropdownMenuItem<int>(
                        value: p.id,
                        child: Text('${p.nome} (R\$ ${p.preco.toStringAsFixed(2)})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setModalState(() {
                        produtoIdSelecionado = val!;
                        final prod = _produtosDisponiveis.firstWhere((p) => p.id == val);
                        precoUnitario = prod.preco;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: qtdController,
                    decoration: const InputDecoration(labelText: 'Quantidade', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: medidasController,
                    decoration: const InputDecoration(labelText: 'Medidas / Observações do Item (ex: Tam M)', border: OutlineInputBorder()),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                int qtd = int.tryParse(qtdController.text) ?? 1;
                setState(() {
                  _itensOs.add(ItemOs(
                    produtoId: produtoIdSelecionado,
                    quantidade: qtd,
                    valorUnitario: precoUnitario,
                    medidas: medidasController.text.isEmpty ? null : medidasController.text,
                  ));
                });
                Navigator.pop(context);
              },
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _descontoController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_formKey.currentState!.validate()) {
      if (_clienteIdSelecionado == null || _atendenteIdSelecionado == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Selecione o Cliente e o Atendente!'), backgroundColor: Colors.red),
        );
        return;
      }

      if (_itensOs.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Adicione pelo menos um produto à Ordem de Serviço!'), backgroundColor: Colors.red),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        final osModel = OrdemServico(
          id: widget.osParaEditar?.id,
          codigoRastreio: _codigoController.text,
          idCliente: _clienteIdSelecionado!,
          idAtendente: _atendenteIdSelecionado!,
          statusOs: _statusSelecionado,
          valorTotal: _calcularValorTotal,
          desconto: double.tryParse(_descontoController.text) ?? 0.0,
          observacoes: _observacoesController.text.isEmpty ? null : _observacoesController.text,
          itens: _itensOs,
        );

        if (widget.osParaEditar == null) {
          await _osService.criarOrdem(osModel);
        } else {
          await _osService.atualizarOrdem(widget.osParaEditar!.id!, osModel);
        }

        if (mounted) {
          Navigator.pop(context, true);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.osParaEditar == null ? 'Ordem criada com sucesso!' : 'Ordem atualizada com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao guardar: $e'), backgroundColor: Colors.red),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdicao = widget.osParaEditar != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdicao ? 'Editar Ordem de Serviço' : 'Nova Ordem de Serviço'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: _isLoadingDados
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _codigoController,
                      decoration: const InputDecoration(
                        labelText: 'Código de Rastreio',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.qr_code),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Insira o código de rastreio' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _clienteIdSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Cliente',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      items: _clientes.map((cliente) {
                        return DropdownMenuItem<int>(
                          value: cliente.id,
                          child: Text(cliente.nome),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => _clienteIdSelecionado = value),
                      validator: (value) => value == null ? 'Selecione um cliente' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _atendenteIdSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Atendente',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.badge),
                      ),
                      items: _atendentes.isEmpty 
                        ? [const DropdownMenuItem(value: 0, child: Text('Nenhum atendente cadastrado'))]
                        : _atendentes.map((atendente) {
                            return DropdownMenuItem<int>(
                              value: atendente.id,
                              child: Text(atendente.nome),
                            );
                          }).toList(),
                      onChanged: _atendentes.isEmpty ? null : (value) => setState(() => _atendenteIdSelecionado = value),
                      validator: (value) => value == null || value == 0 ? 'Selecione um atendente' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: _statusSelecionado,
                      decoration: const InputDecoration(
                        labelText: 'Status da OS',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.flag),
                      ),
                      items: _statusList.map((status) {
                        return DropdownMenuItem(value: status, child: Text(status));
                      }).toList(),
                      onChanged: (value) => setState(() => _statusSelecionado = value!),
                    ),
                    const SizedBox(height: 20),
                    
                    // Secção de Produtos / Itens da OS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Produtos / Itens da OS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ElevatedButton.icon(
                          onPressed: _adicionarItemModal,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Adicionar Item'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _itensOs.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12.0),
                            child: Text('Nenhum produto adicionado ainda.', style: TextStyle(color: Colors.grey)),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _itensOs.length,
                            itemBuilder: (context, index) {
                              final item = _itensOs[index];
                              final produtoNome = _produtosDisponiveis.firstWhere(
                                (p) => p.id == item.produtoId,
                                orElse: () => Produto(id: 0, nome: 'Produto desconhecido', preco: item.valorUnitario, descricao: ''),
                              ).nome;

                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                  title: Text('$produtoNome (Qtd: ${item.quantidade})'),
                                  subtitle: Text('Unitário: R\$ ${item.valorUnitario.toStringAsFixed(2)} ${item.medidas != null ? "| Medidas: ${item.medidas}" : ""}'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      setState(() {
                                        _itensOs.removeAt(index);
                                      });
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _descontoController,
                            decoration: const InputDecoration(
                              labelText: 'Desconto (R\$)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.money_off),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              border: Border.all(color: Colors.blue.shade200),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Total: R\$ ${_calcularValorTotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _observacoesController,
                      decoration: const InputDecoration(
                        labelText: 'Observações Gerais',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.note),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _isLoading ? null : _salvar,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(isEdicao ? 'Atualizar Ordem de Serviço' : 'Guardar Ordem de Serviço', 
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}