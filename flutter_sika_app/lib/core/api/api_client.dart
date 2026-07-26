import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'api_exception.dart';
import '../auth/auth_storage.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._internal();
  ApiClient._internal();

  String _baseUrl = 'https://api.businesspadi.com';

  void setBaseUrl(String url) {
    _baseUrl = url.replaceAll(RegExp(r'/+$'), '');
  }

  String get baseUrl => _baseUrl;

  Future<Map<String, String>> _headers() async {
    final token = await AuthStorage.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final url = '$_baseUrl$path';
    if (queryParameters != null && queryParameters.isNotEmpty) {
      return Uri.parse(url).replace(queryParameters: queryParameters);
    }
    return Uri.parse(url);
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? queryParameters}) async {
    final response = await http.get(
      _uri(path, queryParameters),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body}) async {
    final response = await http.post(
      _uri(path),
      headers: await _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) async {
    final response = await http.put(
      _uri(path),
      headers: await _headers(),
      body: body != null ? jsonEncode(body) : null,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> delete(String path) async {
    final response = await http.delete(
      _uri(path),
      headers: await _headers(),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> upload(String path, {
    required Uint8List bytes,
    required String fileName,
    String fieldName = 'file',
    Map<String, String>? fields,
  }) async {
    final token = await AuthStorage.getToken();
    final request = http.MultipartRequest('POST', _uri(path));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';

    request.files.add(http.MultipartFile.fromBytes(fieldName, bytes, filename: fileName));

    if (fields != null) {
      request.fields.addAll(fields);
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return _handleResponse(response);
  }

  Future<http.Response> getRaw(String path, {Map<String, String>? queryParameters}) async {
    return await http.get(
      _uri(path, queryParameters),
      headers: await _headers(),
    );
  }

  Future<Map<String, dynamic>> _handleResponse(http.Response response) async {
    if (response.statusCode == 401) {
      await AuthStorage.clear();
      throw ApiException(
        message: 'Session expired. Please log in again.',
        statusCode: 401,
        code: 'UNAUTHORIZED',
      );
    }

    final body = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is Map<String, dynamic>) {
        if (body.containsKey('data')) {
          return body['data'] is Map<String, dynamic> ? body['data'] : body;
        }
        return body;
      }
      return {'data': body};
    }

    throw ApiException.fromResponse(response.statusCode, body);
  }
}
