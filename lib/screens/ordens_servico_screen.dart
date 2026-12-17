import 'package:flutter/material.dart';
import '../models/ordem_servico.dart';
import '../services/ordem_servico_service.dart';
import 'ordem_servico_form_screen.dart';

class OrdensServicoScreen extends StatefulWidget {
  const OrdensServicoScreen({super.key});

  @override
  State<OrdensServicoScreen> createState() => _OrdensServicoScreenState();
}

class _OrdensServicoScreenState extends State<OrdensServicoScreen> {
  final OrdemServicoService _osService = OrdemServicoService();
  late Future<List<OrdemServico>> _futureOrdens;

  @override
  void initState() {
    super.initState();
    _carregarOrdens();
  }

  void _carregarOrdens() {
    setState(() {
      _futureOrdens = _osService.listarOrdens();
    });
  }

  Color _corStatus(String status) {
    switch (status) {
      case 'EM_ABERTO':
        return Colors.orange;
      case 'APROVADO':
        return Colors.blue;
      case 'EM_CORTE':
      case 'EM_COSTURA':
        return Colors.purple;
      case 'CONCLUIDO':
        return Colors.green;
      case 'CANCELADO':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _abrirFormulario({OrdemServico? os}) async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrdemServicoFormScreen(osParaEditar: os),
      ),
    );
    if (resultado == true) {
      _carregarOrdens();
    }
  }

  Future<void> _confirmarDelecao(OrdemServico os) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Ordem de Serviço'),
        content: Text('Tem a certeza que deseja eliminar a OS "${os.codigoRastreio}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true && os.id != null) {
      try {
        await _osService.deletarOrdem(os.id!);
        _carregarOrdens();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Ordem de serviço eliminada com sucesso!'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao eliminar: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<OrdemServico>>(
      future: _futureOrdens,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Erro ao ligar ao servidor:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            ),
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('Nenhuma ordem de serviço registada.', style: TextStyle(fontSize: 16, color: Colors.grey)),
          );
        }

        final ordens = snapshot.data!;

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: ordens.length,
          itemBuilder: (context, index) {
            final os = ordens[index];
            return Card(
              elevation: 4,
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _corStatus(os.statusOs).withValues(alpha: 0.2),
                  child: Icon(Icons.assignment, color: _corStatus(os.statusOs)),
                ),
                title: Text(os.codigoRastreio, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Total: R\$ ${os.valorTotal.toStringAsFixed(2)} • Status: ${os.statusOs}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent),
                      onPressed: () => _abrirFormulario(os: os), // Botão de Editar
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent),
                      onPressed: () => _confirmarDelecao(os), // Botão de Eliminar
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}