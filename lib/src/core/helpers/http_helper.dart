import 'dart:async';
import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:http/http.dart';

import '../constants/strings.dart';
import '../errors/exceptions.dart';
import 'storage_helper.dart';

/// Sends JSON requests to the API and turns failures into [AppException]s.
abstract class HttpHelper {
  Future<dynamic> get(String path);

  Future<dynamic> post(String path, {Object? body});

  Future<dynamic> put(String path, {Object? body});

  Future<dynamic> delete(String path);

  /// Full URL of a file the API serves, such as a product picture.
  String fileUrl(String path);
}

enum _Verb { get, post, put, delete }

class HttpHelperImpl implements HttpHelper {
  final String host;
  final String basePath;
  final Client client;
  final StorageHelper storage;
  final Duration timeout;

  HttpHelperImpl({
    required this.host,
    required this.basePath,
    required this.client,
    required this.storage,
    this.timeout = const Duration(seconds: 15),
  });

  @override
  Future<dynamic> get(String path) => _send(_Verb.get, path);

  @override
  Future<dynamic> post(String path, {Object? body}) => _send(_Verb.post, path, body: body);

  @override
  Future<dynamic> put(String path, {Object? body}) => _send(_Verb.put, path, body: body);

  @override
  Future<dynamic> delete(String path) => _send(_Verb.delete, path);

  @override
  String fileUrl(String path) => Uri.http(host, '$basePath/$path').toString();

  Future<dynamic> _send(_Verb verb, String path, {Object? body}) async {
    final uri = Uri.http(host, '$basePath$path');
    final token = storage.getString(accessTokenKey) ?? '';
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    final encoded = body == null ? null : jsonEncode(body);
    dev.log('${verb.name.toUpperCase()} $uri', name: 'http');

    final Response response;
    try {
      response = await switch (verb) {
        _Verb.get => client.get(uri, headers: headers),
        _Verb.post => client.post(uri, headers: headers, body: encoded),
        _Verb.put => client.put(uri, headers: headers, body: encoded),
        _Verb.delete => client.delete(uri, headers: headers),
      }
          .timeout(timeout);
    } on SocketException catch (e) {
      throw NetworkException(e.message);
    } on ClientException catch (e) {
      throw NetworkException(e.message);
    } on TimeoutException {
      throw const NetworkException('The server took too long to answer');
    }

    final decoded = _decode(response.body);
    final status = response.statusCode;
    if (status == 401 && token.isNotEmpty) {
      throw const AuthorizationException('The saved login is no longer valid');
    }
    if (status < 200 || status >= 300) {
      throw ServerException(
        'HTTP $status',
        statusCode: status,
        serverMessage: _serverMessage(decoded),
      );
    }
    return decoded;
  }

  static dynamic _decode(String body) {
    if (body.isEmpty) return null;
    try {
      return jsonDecode(body);
    } on FormatException {
      return body;
    }
  }

  /// NestJS and Laravel both put a readable reason in "message".
  static String? _serverMessage(dynamic body) {
    if (body is! Map) return null;
    final message = body['message'];
    if (message is String && message.isNotEmpty) return message;
    if (message is List && message.isNotEmpty) return message.join('\n');
    return null;
  }
}
