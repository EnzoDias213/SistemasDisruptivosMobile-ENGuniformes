import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'produtos_screen.dart';
import 'login_screen.dart';
import 'produto_form_screen.dart';
import 'clientes_screen.dart';
import 'cliente_form_screen.dart';
import 'ordens_servico_screen.dart';
import 'ordem_servico_form_screen.dart';

class MainScreen extends StatefulWidget {
  final UsuarioSessao? usuario;

  const MainScreen({super.key, this.usuario});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  late final List<Widget> _telas;

  final List<String> _titulos = [
    'Produtos',
    'Clientes',
    'Ordens de Serviço',
    'Chat',
  ];

  @override
  void initState() {
    super.initState();
    _telas = [
      const ProdutosScreen(),
      const ClientesScreen(),
      const OrdensServicoScreen(),
      _ChatEquipePanel(usuario: widget.usuario),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final String nomeExibido =
        (widget.usuario?.nome.isNotEmpty ?? false)
            ? widget.usuario!.nome
            : 'Gestor ENG Uniformes';
    final String emailExibido =
        (widget.usuario?.email.isNotEmpty ?? false)
            ? widget.usuario!.email
            : 'admin@enguniformes.com';

    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_currentIndex]),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: _telas[_currentIndex],
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(nomeExibido),
              accountEmail: Text(emailExibido),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.business, size: 40, color: Colors.blueAccent),
              ),
              decoration: const BoxDecoration(color: Colors.blueAccent),
            ),
            ListTile(
              leading: const Icon(Icons.checkroom),
              title: const Text('Produtos'),
              selected: _currentIndex == 0,
              onTap: () {
                setState(() => _currentIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Clientes'),
              selected: _currentIndex == 1,
              onTap: () {
                setState(() => _currentIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.assignment),
              title: const Text('Ordens de Serviço'),
              selected: _currentIndex == 2,
              onTap: () {
                setState(() => _currentIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat),
              title: const Text('Chat'),
              selected: _currentIndex == 3,
              onTap: () {
                setState(() => _currentIndex = 3);
                Navigator.pop(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Terminar Sessão', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: _currentIndex <= 2
          ? FloatingActionButton.extended(
              onPressed: () async {
                if (_currentIndex == 0) {
                  final resultado = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ProdutoFormScreen()),
                  );
                  if (resultado == true) {
                    setState(() {});
                  }
                } else if (_currentIndex == 1) {
                  final resultado = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ClienteFormScreen()),
                  );
                  if (resultado == true) {
                    setState(() {});
                  }
                } else if (_currentIndex == 2) {
                  final resultado = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const OrdemServicoFormScreen()),
                  );
                  if (resultado == true) {
                    setState(() {});
                  }
                }
              },
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: Text(
                _currentIndex == 0
                    ? 'Novo Uniforme'
                    : _currentIndex == 1
                        ? 'Novo Cliente'
                        : 'Nova OS',
              ),
            )
          : null,
    );
  }
}

class _ChatEquipePanel extends StatefulWidget {
  final UsuarioSessao? usuario;

  const _ChatEquipePanel({this.usuario});

  @override
  State<_ChatEquipePanel> createState() => _ChatEquipePanelState();
}

class _ChatEquipePanelState extends State<_ChatEquipePanel> {
  static const String _chatBaseUrl = 'http://localhost:8080/api/chat';
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List _mensagens = [];
  bool _carregando = true;
  bool _enviando = false;
  Timer? _pollingTimer;

  int get _idRemetente {
    if (widget.usuario != null && widget.usuario!.id > 0) {
      return widget.usuario!.id;
    }
    return 1;
  }

  String get _perfilRemetente {
    final String perfil = widget.usuario?.perfil ?? '';
    return perfil.isNotEmpty ? perfil : 'ADMIN';
  }

  @override
  void initState() {
    super.initState();
    _carregarMensagens(exibirLoading: true);
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _carregarMensagens(exibirLoading: false);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _carregarMensagens({required bool exibirLoading}) async {
    if (exibirLoading && mounted) {
      setState(() => _carregando = true);
    }

    try {
      final response = await http.get(Uri.parse('$_chatBaseUrl/mensagens'));
      if (!mounted) return;

      if (response.statusCode == 200) {
        final List <dynamic> decoded =
            jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
        final List lista = decoded
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();

        setState(() {
          _mensagens = lista;
          _carregando = false;
        });
      } else {
        setState(() => _carregando = false);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  Future<void> _enviarMensagem() async {
    final String texto = _msgController.text.trim();
    if (texto.isEmpty || _enviando) return;

    setState(() => _enviando = true);

    try {
      final response = await http.post(
        Uri.parse('$_chatBaseUrl/mensagens'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'idRemetente': _idRemetente,
          'perfilRemetente': _perfilRemetente,
          'conteudo': texto,
        }),
      );

      if (!mounted) return;
      setState(() => _enviando = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _msgController.clear();
        await _carregarMensagens(exibirLoading: false);
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent + 120,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.body.isNotEmpty
                  ? utf8.decode(response.bodyBytes)
                  : 'Falha ao enviar mensagem.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _enviando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao enviar mensagem: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: _carregando
              ? const Center(child: CircularProgressIndicator())
              : _mensagens.isEmpty
                  ? const Center(child: Text('Nenhuma mensagem ainda.'))
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: _mensagens.length,
                      itemBuilder: (context, index) {
                        final msg = _mensagens[index];
                        final int remetenteId = int.tryParse(
                              (msg['idRemetente'] ?? msg['id_remetente'] ?? '').toString(),
                            ) ??
                            0;
                        final bool ehMinha = remetenteId == _idRemetente;
                        final String perfil =
                            (msg['perfilRemetente'] ?? msg['perfil_remetente'] ?? 'USUARIO')
                                .toString();
                        final String conteudo = (msg['conteudo'] ?? '').toString();

                        return Align(
                          alignment:
                              ehMinha ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            constraints: const BoxConstraints(maxWidth: 420),
                            decoration: BoxDecoration(
                              color: ehMinha ? Colors.blueAccent : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  perfil,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: ehMinha ? Colors.white70 : Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  conteudo,
                                  style: TextStyle(
                                    color: ehMinha ? Colors.white : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _msgController,
                  decoration: const InputDecoration(
                    hintText: 'Digite uma mensagem...',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _enviarMensagem(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _enviando ? null : _enviarMensagem,
                icon: _enviando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send),
              ),
            ],
          ),
        ),
      ],
    );
  }
}