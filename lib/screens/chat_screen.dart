import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  final String remetenteNome; // Ex: 'Gestor' ou 'Cliente'

  const ChatScreen({super.key, required this.remetenteNome});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _mensagemController = TextEditingController();
  
  // Lista simulada de mensagens iniciais do chat
  final List _mensagens = [
    {
      'remetente': 'Gestor',
      'texto': 'Olá! Recebemos a sua solicitação de uniformes. Podemos confirmar os tamanhos?',
      'horario': '10:15',
    },
    {
      'remetente': 'Cliente',
      'texto': 'Olá! Sim, são 5 tamanhos M e 5 tamanhos G por favor.',
      'horario': '10:16',
    },
  ];

  @override
  void dispose() {
    _mensagemController.dispose();
    super.dispose();
  }

  void _enviarMensagem() {
    if (_mensagemController.text.trim().isEmpty) return;

    setState(() {
      _mensagens.add({
        'remetente': widget.remetenteNome,
        'texto': _mensagemController.text.trim(),
        'horario': TimeOfDay.now().format(context),
      });
    });

    _mensagemController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat de Atendimento - ${widget.remetenteNome}'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Área de listagem das mensagens
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: _mensagens.length,
              itemBuilder: (context, index) {
                final msg = _mensagens[index];
                bool souEu = msg['remetente'] == widget.remetenteNome;

                return Align(
                  alignment: souEu ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4.0),
                    padding: const EdgeInsets.all(12.0),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: souEu ? Colors.blueAccent : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg['remetente']!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: souEu ? Colors.white70 : Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          msg['texto']!,
                          style: TextStyle(
                            fontSize: 15,
                            color: souEu ? Colors.white : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Text(
                            msg['horario']!,
                            style: TextStyle(
                              fontSize: 10,
                              color: souEu ? Colors.white60 : Colors.black45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Barra inferior para escrever e enviar a mensagem
          Container(
            padding: const EdgeInsets.all(8.0),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _mensagemController,
                    decoration: const InputDecoration(
                      hintText: 'Digite a sua mensagem...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    onSubmitted: (_) => _enviarMensagem(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blueAccent),
                  onPressed: _enviarMensagem,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}