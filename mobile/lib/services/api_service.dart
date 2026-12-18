import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/app_user.dart';
import '../models/book.dart';
import '../models/loan.dart';
import '../models/publisher.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;
  @override
  String toString() => message;
}

class AuthResult {
  const AuthResult(this.user, this.token);
  final AppUser user;
  final String token;
}

class ApiService {
  ApiService({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  String? token;
  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');
  Map<String, String> get _headers => {
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  dynamic _decode(http.Response response) {
    dynamic body;
    try {
      body = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
    } catch (_) {
      body = <String, dynamic>{};
    }
    if (response.statusCode >= 200 && response.statusCode < 300) return body;
    var message = body is Map
        ? (body['message'] ?? body['error'] ?? 'Permintaan gagal.')
        : 'Permintaan gagal.';
    if (body is Map && body['errors'] is Map) {
      final errors = body['errors'] as Map;
      if (errors.isNotEmpty &&
          errors.values.first is List &&
          (errors.values.first as List).isNotEmpty)
        message = (errors.values.first as List).first;
    }
    throw ApiException(response.statusCode, message.toString());
  }

  List<dynamic> _items(dynamic body) =>
      body is Map && body['data'] is List ? body['data'] as List : <dynamic>[];
  Map<String, dynamic> _data(dynamic body) => body is Map && body['data'] is Map
      ? Map<String, dynamic>.from(body['data'] as Map)
      : <String, dynamic>{};

  Future<AuthResult> login(String email, String password) async {
    final response = await _client.post(
      _uri('/auth/login'),
      headers: {..._headers, 'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'device_name': '${ApiConfig.appTitle} Android',
      }),
    );
    final data = _data(_decode(response));
    final publisher = data['publisher'] is Map
        ? Map<String, dynamic>.from(data['publisher'] as Map)
        : null;
    return AuthResult(
      AppUser.fromJson(
        Map<String, dynamic>.from(data['user'] as Map),
        publisherId: (publisher?['id'] as num?)?.toInt(),
      ),
      data['token'].toString(),
    );
  }

  Future<AuthResult> register(
    String name,
    String email,
    String password,
  ) async {
    final response = await _client.post(
      _uri('/auth/register'),
      headers: {..._headers, 'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'device_name': '${ApiConfig.appTitle} Android',
      }),
    );
    final data = _data(_decode(response));
    return AuthResult(
      AppUser.fromJson(Map<String, dynamic>.from(data['user'] as Map)),
      data['token'].toString(),
    );
  }

  Future<AppUser> me() async {
    final data = _data(
      _decode(await _client.get(_uri('/auth/me'), headers: _headers)),
    );
    final user = data['user'] is Map
        ? Map<String, dynamic>.from(data['user'] as Map)
        : data;
    final publisher = data['publisher'] is Map
        ? Map<String, dynamic>.from(data['publisher'] as Map)
        : null;
    return AppUser.fromJson(
      user,
      publisherId: (publisher?['id'] as num?)?.toInt(),
    );
  }

  Future<void> logout() async {
    _decode(await _client.post(_uri('/auth/logout'), headers: _headers));
  }

  Future<List<Book>> getBooks() async =>
      _items(_decode(await _client.get(_uri('/books'), headers: _headers)))
          .map((e) => Book.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
  Future<List<Publisher>> getPublishers() async =>
      _items(_decode(await _client.get(_uri('/publishers'), headers: _headers)))
          .map((e) => Publisher.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
  Future<void> saveBook(
    Map<String, String> fields, {
    String? filePath,
    int? id,
  }) async {
    final request = http.MultipartRequest(
      'POST',
      _uri(id == null ? '/books' : '/books/$id'),
    );
    request.headers.addAll(_headers);
    request.fields.addAll(fields);
    if (id != null) request.fields['_method'] = 'PATCH';
    if (filePath != null)
      request.files.add(await http.MultipartFile.fromPath('cover', filePath));
    final response = await http.Response.fromStream(
      await _client.send(request),
    );
    _decode(response);
  }

  Future<void> deleteBook(int id) async {
    _decode(await _client.delete(_uri('/books/$id'), headers: _headers));
  }

  Future<void> savePublisher(Map<String, String> fields, {int? id}) async {
    final response = await (id == null
        ? _client.post(
            _uri('/publishers'),
            headers: {..._headers, 'Content-Type': 'application/json'},
            body: jsonEncode(fields),
          )
        : _client.patch(
            _uri('/publishers/$id'),
            headers: {..._headers, 'Content-Type': 'application/json'},
            body: jsonEncode(fields),
          ));
    _decode(response);
  }

  Future<void> deletePublisher(int id) async {
    _decode(await _client.delete(_uri('/publishers/$id'), headers: _headers));
  }

  Future<List<Loan>> getLoans() async =>
      _items(_decode(await _client.get(_uri('/loans'), headers: _headers)))
          .map((e) => Loan.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
  Future<void> borrow(int bookId) async {
    _decode(
      await _client.post(
        _uri('/loans'),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode({'book_id': bookId}),
      ),
    );
  }

  Future<void> updateLoan(int id, String status) async {
    _decode(
      await _client.patch(
        _uri('/loans/$id'),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode({'status': status}),
      ),
    );
  }

  Future<void> deleteLoan(int id) async {
    _decode(await _client.delete(_uri('/loans/$id'), headers: _headers));
  }

  String coverUri(int id) => '${ApiConfig.baseUrl}/books/$id/cover';
}
