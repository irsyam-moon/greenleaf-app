import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../config.dart';
import 'session.dart';

class ApiException implements Exception {
  final String message;
  final int status;
  ApiException(this.message, this.status);
  @override
  String toString() => message;
}

class Api {
  static Future<Map<String, String>> _headers({bool json = true}) async {
    final t = await Session.token();
    return {
      if (json) 'Content-Type': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  static dynamic _handle(http.Response r) {
    Map body;
    try {
      body = jsonDecode(r.body);
    } catch (_) {
      throw ApiException('Respons server tidak valid', r.statusCode);
    }
    if (r.statusCode >= 200 && r.statusCode < 300) return body['data'];
    throw ApiException(body['message'] ?? 'Terjadi kesalahan', r.statusCode);
  }

  static Future<dynamic> get(String path) async {
    try {
      return _handle(
        await http
            .get(Uri.parse('$baseUrl$path'), headers: await _headers())
            .timeout(const Duration(seconds: 15)),
      );
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet', 0);
    } on http.ClientException {
      throw ApiException('Tidak dapat terhubung ke server', 0);
    }
  }

  static Future<dynamic> send(String method, String path, Map body) async {
    try {
      final req = http.Request(method, Uri.parse('$baseUrl$path'))
        ..headers.addAll(await _headers())
        ..body = jsonEncode(body);
      return _handle(await http.Response.fromStream(await req.send()));
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet', 0);
    } on http.ClientException {
      throw ApiException('Tidak dapat terhubung ke server', 0);
    }
  }

  static Future<dynamic> delete(String path) => send('DELETE', path, {});

  // untuk upload foto produk / bukti transfer
  static Future<dynamic> multipart(
    String method,
    String path,
    Map<String, String> fields, {
    File? file,
    String fileField = 'image',
  }) async {
    try {
      final req = http.MultipartRequest(method, Uri.parse('$baseUrl$path'))
        ..headers.addAll(await _headers(json: false))
        ..fields.addAll(fields);

      if (file != null) {
        // paksa nama file dan MIME supaya lolos validasi backend
        final isPng = file.path.toLowerCase().endsWith('.png');
        req.files.add(
          await http.MultipartFile.fromPath(
            fileField,
            file.path,
            filename: isPng ? 'upload.png' : 'upload.jpg',
            contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
          ),
        );
      }

      return _handle(await http.Response.fromStream(await req.send()));
    } on SocketException {
      throw ApiException('Tidak ada koneksi internet', 0);
    } on http.ClientException {
      throw ApiException('Tidak dapat terhubung ke server', 0);
    }
  }
}
