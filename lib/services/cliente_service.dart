import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cliente.dart';

class ClienteService {
  // Ajuste o endpoint conforme a sua API Spring Boot para Clientes
  final String baseUrl = 'http://localhost:8080/api/clientes';

  Future<List<Cliente>> listarClientes() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List body = json.decode(utf8.decode(response.bodyBytes));
      return body.map((item) => Cliente.fromJson(item)).toList();
    } else {
      throw Exception('Erro ao carregar clientes do servidor');
    }
  }

  Future<Cliente> criarCliente(Cliente cliente) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(cliente.toJson()),
    );
    
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Cliente.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
    
      throw Exception('Erro ao criar: ${response.body}');
    }
  }

  Future<Cliente> atualizarCliente(int id, Cliente cliente) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(cliente.toJson()),
    );
    if (response.statusCode == 200) {
      return Cliente.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Erro ao atualizar cliente');
    }
  }

  Future<void> deletarCliente(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erro ao eliminar cliente');
    }
  }
}