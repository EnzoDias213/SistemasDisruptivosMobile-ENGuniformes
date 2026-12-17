import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main_screen.dart';
import 'cliente_perfil_screen.dart';

class UsuarioSessao {
  final int id;
  final String nome;
  final String email;
  final String perfil;

  const UsuarioSessao({
    required this.id,
    required this.nome,
    required this.email,
    required this.perfil,
  });

  factory UsuarioSessao.fromJson(Map<String, dynamic> json) {
    final dynamic rawId = json['id'] ?? json['idUsuario'] ?? json['id_usuario'];
    final int parsedId = rawId is int
        ? rawId
        : int.tryParse(rawId?.toString() ?? '') ?? 0;

    return UsuarioSessao(
      id: parsedId,
      nome: (json['nome'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      perfil: (json['perfil'] ?? '').toString().toUpperCase(),
    );
  }

  bool get isStaff =>
      perfil == 'ADMIN' ||
      perfil == 'ATENDENTE' ||
      perfil == 'COSTUREIRA' ||
      perfil == 'ALFAIATE';
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _isLoading = false;

  static const String _baseUrl = 'http://localhost:8080/api/auth';

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _fazerLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final String email = _emailController.text.trim();
    final String senha = _senhaController.text;

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'senha': senha,
        }),
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        final Map<String, dynamic> dados =
            jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
        final UsuarioSessao sessao = UsuarioSessao.fromJson(dados);

        if (sessao.id <= 0 || sessao.perfil.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Resposta de login inválida: id ou perfil não retornado.'),
              backgroundColor: Colors.red,
            ),
          );
          return;
        }

        if (sessao.isStaff) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => MainScreen(usuario: sessao),
            ),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => ClientePerfilScreen(usuario: sessao),
            ),
          );
        }
      } else {
        final String mensagemErro = response.body.isNotEmpty
            ? utf8.decode(response.bodyBytes)
            : 'E-mail ou palavra-passe incorretos!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(mensagemErro),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao conectar ao servidor: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _abrirModalCadastro() {
    final nomeController = TextEditingController();
    final emailCadController = TextEditingController();
    final senhaCadController = TextEditingController();
    final formCadKey = GlobalKey<FormState>();
    bool enviandoCadastro = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.person_add, color: Colors.blueAccent),
              SizedBox(width: 8),
              Text('Criar Conta de Cliente'),
            ],
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formCadKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(
                      labelText: 'Nome Completo / Empresa',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Informe seu nome' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCadController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty ? 'Informe o e-mail' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: senhaCadController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Palavra-passe',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Crie uma palavra-passe' : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: enviandoCadastro ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
              onPressed: enviandoCadastro
                  ? null
                  : () async {
                      if (!formCadKey.currentState!.validate()) return;

                      setModalState(() => enviandoCadastro = true);

                      try {
                        final response = await http.post(
                          Uri.parse('$_baseUrl/registrar'),
                          headers: {'Content-Type': 'application/json'},
                          body: jsonEncode({
                            'nome': nomeController.text.trim(),
                            'email': emailCadController.text.trim(),
                            'senha': senhaCadController.text,
                          }),
                        );

                        if (!mounted) return;

                        if (response.statusCode == 201 || response.statusCode == 200) {
                          final String emailCadastrado = emailCadController.text.trim();
                          final String senhaCadastrada = senhaCadController.text;

                          Navigator.pop(dialogContext);
                          _emailController.text = emailCadastrado;
                          _senhaController.text = senhaCadastrada;

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                              content: Text('Conta criada com sucesso! Clique em Entrar para acessar.'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          setModalState(() => enviandoCadastro = false);
                          final String msg = response.body.isNotEmpty
                              ? utf8.decode(response.bodyBytes)
                              : 'Não foi possível criar a conta.';
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(msg),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      } catch (e) {
                        if (!mounted) return;
                        setModalState(() => enviandoCadastro = false);
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(
                            content: Text('Erro ao conectar ao servidor: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
              child: enviandoCadastro
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Cadastrar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blueAccent,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.business, size: 60, color: Colors.blueAccent),
                    const SizedBox(height: 16),
                    const Text(
                      'ENG Uniformes',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blueAccent),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'E-mail ou Utilizador',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Insira o utilizador' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _senhaController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Palavra-passe',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (value) => value == null || value.isEmpty ? 'Insira a palavra-passe' : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _isLoading ? null : _fazerLogin,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text('Entrar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _abrirModalCadastro,
                      child: const Text(
                        'Não tem uma conta? Cadastre-se',
                        style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}