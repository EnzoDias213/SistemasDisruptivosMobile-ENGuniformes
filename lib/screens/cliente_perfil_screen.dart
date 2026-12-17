import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'login_screen.dart';

class ClientePerfilScreen extends StatefulWidget {
  final UsuarioSessao? usuario;

  const ClientePerfilScreen({super.key, this.usuario});

  @override
  State<ClientePerfilScreen> createState() => _ClientePerfilScreenState();
}

class _ClientePerfilScreenState extends State<ClientePerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descricaoController = TextEditingController();
  final _quantidadeController = TextEditingController();
  String _tipoUniformeSelecionado = 'Camiseta Polo';

  DateTime? _dataSelecionada;
  TimeOfDay? _horaSelecionada;

  final List _meusPedidos = [
    {
      'id': 102,
      'descricao': '10x Camisetas Polo M (Escola Municipal)',
      'status': 'Pendente Pagamento',
      'valor': 450.00,
      'pago': false,
    },
    {
      'id': 98,
      'descricao': '5x Calças Profissionais G',
      'status': 'Em Produção',
      'valor': 320.00,
      'pago': true,
    },
  ];

  @override
  void dispose() {
    _descricaoController.dispose();
    _quantidadeController.dispose();
    super.dispose();
  }

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _dataSelecionada = picked);
    }
  }

  Future<void> _selecionarHora(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      if (picked.hour < 8 || picked.hour > 18) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor, selecione um horário comercial entre 08:00 e 18:00.'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      setState(() => _horaSelecionada = picked);
    }
  }

  Future<void> _abrirServico() async {
    if (_formKey.currentState!.validate()) {
      if (_dataSelecionada == null || _horaSelecionada == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selecione a data e o horário de atendimento!'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final DateTime dataHoraCompleta = DateTime(
        _dataSelecionada!.year,
        _dataSelecionada!.month,
        _dataSelecionada!.day,
        _horaSelecionada!.hour,
        _horaSelecionada!.minute,
      );

      final double valorCalculado =
          (double.tryParse(_quantidadeController.text) ?? 1) * 45.00;
      final String descricaoCompleta =
          '${_quantidadeController.text}x $_tipoUniformeSelecionado - ${_descricaoController.text}';

      final Map<String, dynamic> novaOs = {
        'descricao': descricaoCompleta,
        'valor': valorCalculado,
        'dataHoraAgendamento': dataHoraCompleta.toIso8601String(),
        if (widget.usuario != null && widget.usuario!.id > 0)
          'idUsuarioCliente': widget.usuario!.id,
      };

      try {
        final response = await http.post(
          Uri.parse('http://localhost:8080/api/ordens-servico'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(novaOs),
        );

        if (!mounted) return;

        if (response.statusCode == 201 || response.statusCode == 200) {
          final dadosSalvos = jsonDecode(response.body);
          setState(() {
            _meusPedidos.insert(0, {
              'id': dadosSalvos['id'] ?? (100 + _meusPedidos.length + 1),
              'descricao': descricaoCompleta,
              'status': 'Pendente Pagamento',
              'valor': valorCalculado,
              'pago': false,
            });
          });

          _descricaoController.clear();
          _quantidadeController.clear();
          setState(() {
            _dataSelecionada = null;
            _horaSelecionada = null;
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ordem de serviço agendada e aberta com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (response.statusCode == 409) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                response.body.isNotEmpty
                    ? response.body
                    : 'Horário já ocupado! Escolha outro slot.',
              ),
              backgroundColor: Colors.red,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erro ao abrir ordem: ${response.body}')),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro de conexão com o servidor: $e')),
        );
      }
    }
  }

  Future<void> _iniciarPagamentoReal(Map<String, dynamic> pedido) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:8080/api/ordens-servico/pagamento/${pedido['id']}'),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String initPoint = data['initPoint'];

        final Uri uri = Uri.parse(initPoint);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Não foi possível abrir o link de pagamento do gateway.'),
            ),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao gerar preferência de pagamento: ${response.body}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao conectar com API de pagamento: $e')),
      );
    }
  }

  void _abrirChatCliente() {
    final int idRemetente =
        (widget.usuario != null && widget.usuario!.id > 0) ? widget.usuario!.id : 1;
    final String perfilRemetente =
        (widget.usuario?.perfil.isNotEmpty ?? false) ? widget.usuario!.perfil : 'CLIENTE';
    final String nomeRemetente =
        (widget.usuario?.nome.isNotEmpty ?? false) ? widget.usuario!.nome : 'Cliente';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _ChatClienteScreen(
          usuarioId: idRemetente,
          perfilUsuario: perfilRemetente,
          nomeUsuario: nomeRemetente,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String nomeCliente =
        (widget.usuario?.nome.isNotEmpty ?? false) ? widget.usuario!.nome : 'Cliente';
    final String emailCliente = widget.usuario?.email ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal do Cliente - ENG Uniformes'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.chat),
            tooltip: 'Abrir Chat',
            onPressed: _abrirChatCliente,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Terminar Sessão',
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.blueAccent,
                      child: Icon(Icons.person, size: 35, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Olá, $nomeCliente!',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            emailCliente.isNotEmpty
                                ? '$emailCliente • Gerencie seus pedidos e pagamentos'
                                : 'Gerencie os seus pedidos e efetue pagamentos',
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Solicitar Novo Uniforme / Agendamento',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        value: _tipoUniformeSelecionado,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de Uniforme',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          'Camiseta Polo',
                          'Calça Profissional',
                          'Jaleco / Blazer',
                          'Boné Personalizado',
                        ]
                            .map((tipo) => DropdownMenuItem(value: tipo, child: Text(tipo)))
                            .toList(),
                        onChanged: (value) => setState(() => _tipoUniformeSelecionado = value!),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _quantidadeController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Quantidade',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.format_list_numbered),
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Informe a quantidade' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _descricaoController,
                        decoration: const InputDecoration(
                          labelText: 'Detalhes ou Observações (ex: Tamanhos M e G)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.note),
                        ),
                        validator: (value) =>
                            value == null || value.isEmpty ? 'Insira uma descrição' : null,
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        title: Text(
                          _dataSelecionada == null
                              ? 'Selecionar Data de Atendimento'
                              : 'Data: ${_dataSelecionada!.day}/${_dataSelecionada!.month}/${_dataSelecionada!.year}',
                        ),
                        trailing: const Icon(Icons.calendar_today, color: Colors.blueAccent),
                        onTap: () => _selecionarData(context),
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        title: Text(
                          _horaSelecionada == null
                              ? 'Selecionar Horário (08:00 às 18:00)'
                              : 'Horário: ${_horaSelecionada!.format(context)}',
                        ),
                        trailing: const Icon(Icons.access_time, color: Colors.blueAccent),
                        onTap: () => _selecionarHora(context),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _abrirServico,
                        icon: const Icon(Icons.add_shopping_cart),
                        label: const Text(
                          'Agendar e Abrir Ordem de Serviço',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Meus Pedidos e Pagamentos',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _meusPedidos.length,
              itemBuilder: (context, index) {
                final pedido = _meusPedidos[index];
                final bool pago = pedido['pago'] as bool;
                final double valor = pedido['valor'] as double;

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: pago
                          ? Colors.green.withValues(alpha: 0.2)
                          : Colors.orange.withValues(alpha: 0.2),
                      child: Icon(
                        pago ? Icons.check_circle : Icons.pending_actions,
                        color: pago ? Colors.green : Colors.orange,
                      ),
                    ),
                    title: Text(
                      'OS #${pedido['id']}\n${pedido['descricao']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Status: ${pedido['status']}'),
                          const SizedBox(height: 2),
                          Text(
                            'Valor: R\$ ${valor.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blueAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    trailing: !pago
                        ? ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => _iniciarPagamentoReal(pedido),
                            icon: const Icon(Icons.payment, size: 18),
                            label: const Text('Pagar Real'),
                          )
                        : const Chip(
                            backgroundColor: Colors.green,
                            label: Text('Pago', style: TextStyle(color: Colors.white)),
                          ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatClienteScreen extends StatefulWidget {
  final int usuarioId;
  final String perfilUsuario;
  final String nomeUsuario;

  const _ChatClienteScreen({
    required this.usuarioId,
    required this.perfilUsuario,
    required this.nomeUsuario,
  });

  @override
  State<_ChatClienteScreen> createState() => _ChatClienteScreenState();
}

class _ChatClienteScreenState extends State<_ChatClienteScreen> {
  static const String _chatBaseUrl = 'http://localhost:8080/api/chat';
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List _mensagens = [];
  bool _carregando = true;
  bool _enviando = false;
  Timer? _pollingTimer;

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
        final List<dynamic> decoded =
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
          'idRemetente': widget.usuarioId,
          'perfilRemetente': widget.perfilUsuario,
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat - ${widget.nomeUsuario}'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: _carregando
                ? const Center(child: CircularProgressIndicator())
                : _mensagens.isEmpty
                    ? const Center(child: Text('Nenhuma mensagem ainda. Fale com a equipe!'))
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
                          final bool ehMinha = remetenteId == widget.usuarioId;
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
                      hintText: 'Escreva para o atendimento / admin...',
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
      ),
    );
  }
}