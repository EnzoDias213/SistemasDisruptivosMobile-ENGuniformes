import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/produto.dart';

class ProdutoService {
  final String baseUrl = 'http://localhost:8080/api/produtos';

  // Método para listar produtos (GET)
  Future<List<Produto>> listarProdutos() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        List<dynamic> body = jsonDecode(utf8.decode(response.bodyBytes));
        return body.map((item) => Produto.fromJson(item)).toList();
      } else {
        throw Exception('Erro ao carregar produtos. Código: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha na ligação com o servidor: $e');
    }
  }

  // NOVO: Método para cadastrar um novo produto (POST)
  Future<bool> criarProduto(Produto produto) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(produto.toJson()),
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      throw Exception('Erro ao criar produto: $e');
    }
  }
  // NOVO: Método para atualizar um produto existente (PUT)
  Future<bool> atualizarProduto(int id, Produto produto) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(produto.toJson()),
      );

      // O Spring Boot pode retornar 200 (OK) ou 204 (No Content) ao atualizar
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw Exception('Erro ao atualizar produto: $e');
    }
  }

  // NOVO: Método para apagar um produto (DELETE)
  Future<bool> deletarProduto(int id) async {
    try {
      final response = await http.delete(Uri.parse('$baseUrl/$id'));

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      throw Exception('Erro ao apagar produto: $e');
    }
  }
}