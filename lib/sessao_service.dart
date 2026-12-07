import 'dart:convert';
import 'package:http/http.dart' as http;
import 'sessao.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class SessaoService {
  /// Emulador Android: http://10.0.2.2:3000/sessoes
  /// iOS (mesmo computador): http://localhost:3000/sessoes
  /// Dispositivo físico: troque pelo IP do computador na rede.
  static const String baseUrl = 'http://10.0.2.2:3000/sessoes';
  static const _headers = {'Content-Type': 'application/json'};
  static const _timeout = Duration(seconds: 10);

  Future<http.Response> _run(Future<http.Response> Function() req) async {
    try {
      final res = await req().timeout(_timeout);
      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw ApiException('A API respondeu com erro ${res.statusCode}.');
      }
      return res;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw ApiException('Não foi possível conectar à API em $baseUrl.');
    }
  }

  Future<List<Sessao>> listar() async {
    final res = await _run(() => http.get(Uri.parse(baseUrl)));
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as List;
    return data.map((e) => Sessao.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> cadastrar(Sessao s) => _run(() =>
      http.post(Uri.parse(baseUrl), headers: _headers, body: jsonEncode(s.toJson())));

  Future<void> atualizar(Sessao s) => _run(() => http.put(
      Uri.parse('$baseUrl/${s.id}'),
      headers: _headers,
      body: jsonEncode(s.toJson())));

  Future<void> excluir(int id) =>
      _run(() => http.delete(Uri.parse('$baseUrl/$id')));
}
