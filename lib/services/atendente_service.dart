import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/atendente.dart';

class AtendenteService {
  final String baseUrl = 'http://localhost:8080/api/atendentes';

  Future<List<Atendente>> listarAtendentes() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      Iterable jsonList = json.decode(utf8.decode(response.bodyBytes));
      return jsonList.map((json) => Atendente.fromJson(json)).toList();
    } else {
      throw Exception('Erro ao carregar atendentes');
    }
  }

  Future<Atendente> criarAtendente(Atendente atendente) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(atendente.toJson()),
    );
    if (response.statusCode == 201) {
      return Atendente.fromJson(json.decode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Erro ao criar atendente: ${response.body}');
    }
  }
}