import 'package:flutter/material.dart';
import '../models/produto.dart';
import '../services/produto_service.dart';

class ProdutoFormScreen extends StatefulWidget {
  final Produto? produtoParaEditar; // Se for null, é criação. Se tiver dados, é edição.

  const ProdutoFormScreen({super.key, this.produtoParaEditar});

  @override
  State<ProdutoFormScreen> createState() => _ProdutoFormScreenState();
}

class _ProdutoFormScreenState extends State<ProdutoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeController;
  late final TextEditingController _descricaoController;
  late final TextEditingController _precoController;
  late final TextEditingController _imagemController;
  
  final ProdutoService _produtoService = ProdutoService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Preenche os campos se estivermos a editar um produto existente
    _nomeController = TextEditingController(text: widget.produtoParaEditar?.nome ?? '');
    _descricaoController = TextEditingController(text: widget.produtoParaEditar?.descricao ?? '');
    _precoController = TextEditingController(text: widget.produtoParaEditar?.preco.toString() ?? '');
    _imagemController = TextEditingController(text: widget.produtoParaEditar?.imagem ?? '');
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _descricaoController.dispose();
    _precoController.dispose();
    _imagemController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final produto = Produto(
          id: widget.produtoParaEditar?.id, // Garante que o ID vai junto para a edição
          nome: _nomeController.text,
          descricao: _descricaoController.text.isEmpty ? null : _descricaoController.text,
          preco: double.parse(_precoController.text.replaceAll(',', '.')),
          imagem: _imagemController.text.isEmpty ? null : _imagemController.text,
        );

        if (widget.produtoParaEditar == null) {
          await _produtoService.criarProduto(produto);
        } else {
          final sucesso = await _produtoService.atualizarProduto(produto.id!, produto);
          if (!sucesso) {
            throw Exception('O servidor recusou a atualização.');
          }
        }

        if (mounted) {
          Navigator.pop(context, true); // Volta e atualiza a lista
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
    final bool isEdicao = widget.produtoParaEditar != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdicao ? 'Editar Uniforme' : 'Novo Uniforme - ENG Uniformes'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome do Uniforme',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.shopping_bag),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Por favor, insira o nome' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precoController,
                decoration: const InputDecoration(
                  labelText: 'Preço (R\$)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Por favor, insira o preço';
                  if (double.tryParse(value.replaceAll(',', '.')) == null) return 'Insira um valor válido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imagemController,
                decoration: const InputDecoration(
                  labelText: 'URL da Imagem (Opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _salvar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(isEdicao ? 'Atualizar Uniforme' : 'Guardar Uniforme', 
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