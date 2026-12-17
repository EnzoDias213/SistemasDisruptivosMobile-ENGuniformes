import 'package:flutter/material.dart';
import '../services/ordem_servico_service.dart';
import '../services/cliente_service.dart';
import 'ordem_servico_form_screen.dart';
import 'produtos_screen.dart';      // Importe a tela de produtos
import 'clientes_screen.dart';      // Importe a tela de clientes
import 'ordens_servico_screen.dart';  // Importe a tela de ordens de serviço
import 'chat_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _osService = OrdemServicoService();
  final _clienteService = ClienteService();

  bool _isLoading = true;
  Map<String, dynamic> _resumo = {};
  int _totalClientes = 0;

  @override
  void initState() {
    super.initState();
    _carregarDadosDashboard();
  }

  Future<void> _carregarDadosDashboard() async {
    try {
      final resumoData = await _osService.obterResumoDashboard();
      final clientesList = await _clienteService.listarClientes();

      setState(() {
        _resumo = resumoData;
        _totalClientes = clientesList.length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar dashboard: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ENG Uniformes - Gestão'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        // Adiciona o botão de menu explicitamente para abrir o Drawer na Web/Mobile
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      // Menu Lateral (Drawer) Integrado
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Gestor ENG Uniformes', style: TextStyle(fontWeight: FontWeight.bold)),
              accountEmail: Text('admin@enguniformes.com'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.business, size: 40, color: Colors.blueAccent),
              ),
              decoration: BoxDecoration(color: Colors.blueAccent),
            ),
            // Painel do Gestor padronizado igual aos outros atalhos
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Painel do Gestor'),
              onTap: () {
                Navigator.pop(context); // Fecha o menu pois já está no dashboard
              },
            ),
            ListTile(
              leading: const Icon(Icons.inventory_2),
              title: const Text('Produtos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProdutosScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Clientes'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ClientesScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Ordens de Serviço'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const OrdensServicoScreen()),
                );
              },
            ),
            ListTile(
  leading: const Icon(Icons.chat),
  title: const Text('Chat com Clientes'),
  onTap: () {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChatScreen(remetenteNome: 'Gestor')),
    );
  },
),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Terminar Sessão', style: TextStyle(color: Colors.red)),
              onTap: () {
                // Fecha o drawer e limpa a pilha de navegação voltando para o Login
                Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
              },
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _carregarDadosDashboard,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  const Text(
                    'Painel do Gestor',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  // Grelha de Indicadores (Cards)
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildCardIndicador(
                        'OS em Aberto',
                        '${_resumo['totalOsAberto'] ?? 0}',
                        Icons.pending_actions,
                        Colors.orange,
                      ),
                      _buildCardIndicador(
                        'Faturamento (Concluídas)',
                        'R\$ ${(_resumo['faturamentoTotal'] ?? 0.0).toStringAsFixed(2)}',
                        Icons.attach_money,
                        Colors.green,
                      ),
                      _buildCardIndicador(
                        'Clientes Cadastrados',
                        '$_totalClientes',
                        Icons.people,
                        Colors.blue,
                      ),
                      _buildCardIndicador(
                        'Total de Ordens',
                        '${_resumo['totalOrdens'] ?? 0}',
                        Icons.assignment,
                        Colors.purple,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Atalhos Rápidos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  
                  // Botões de Atalho
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.blueAccent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OrdemServicoFormScreen()),
                      );
                      _carregarDadosDashboard();
                    },
                    icon: const Icon(Icons.add_circle),
                    label: const Text('Criar Nova Ordem de Serviço', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildCardIndicador(String titulo, String valor, IconData icone, Color cor) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, size: 32, color: cor),
            const Spacer(),
            Text(
              valor,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cor),
            ),
            const SizedBox(height: 4),
            Text(
              titulo,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}