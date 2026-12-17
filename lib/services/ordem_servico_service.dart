import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/ordem_servico.dart';

class OrdemServicoService {
  final String baseUrl = 'http://localhost:8080/api/ordens-servico';

  Future<List<OrdemServico>> listarOrdens() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List body = json.decode(utf8.decode(response.bodyBytes));
      return body.map((item) => OrdemServico.fromJson(item)).toList();
    } else {
      throw Exception('Erro ao carregar ordens de serviço do servidor');
    }
  }

  Future<OrdemServico> criarOrdem(OrdemServico os) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(os.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return OrdemServico.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Erro ao criar ordem de serviço: ${response.body}');
    }
  }

  Future obterResumoDashboard() async {
    final response = await http.get(Uri.parse('$baseUrl/dashboard/resumo'));
    if (response.statusCode == 200) {
      return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } else {
      throw Exception('Erro ao carregar resumo do dashboard');
    }
  }

  Future<void> deletarOrdem(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erro ao eliminar ordem de serviço');
    }
  }

  Future<OrdemServico> atualizarOrdem(int id, OrdemServico os) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(os.toJson()),
    );
    if (response.statusCode == 200) {
      return OrdemServico.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Erro ao atualizar ordem de serviço: ${response.body}');
    }
  }
}