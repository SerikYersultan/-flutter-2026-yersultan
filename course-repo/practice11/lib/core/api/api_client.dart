import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'socket_exception_stub.dart' if (dart.library.io) 'dart:io' as io;

const _debugMode =
    !bool.fromEnvironment('dart.vm.product') &&
    !bool.fromEnvironment('dart.vm.profile');

class ApiClient {
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  factory ApiClient.createDefault({
    String host = 'jsonplaceholder.typicode.com',
  }) {
    return ApiClient(http.Client(), host: host);
  }

  final http.Client _client;
  final String host;

  void close() => _client.close();

  Map<String, String> get headers => const {'Accept': 'application/json'};

  Future<http.Response> get(Uri uri) async {
    final response = await _send(() => _client.get(uri, headers: headers));
    _logResponse(response);
    return response;
  }

  Future<http.Response> post(
    Uri uri, {
    required Map<String, String> headers,
    required String body,
  }) async {
    final response = await _send(
      () =>
          _client.post(uri, headers: {...this.headers, ...headers}, body: body),
    );
    _logResponse(response);
    return response;
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on io.SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void check(http.Response response) => _check(response);

  void _check(http.Response response) {
    if (response.statusCode == 401) {
      throw const UnauthorizedException();
    }
    if (response.statusCode == 404) {
      throw const NotFoundException();
    }
    if (response.statusCode >= 500) {
      throw ServerException(response.statusCode);
    }
  }

  dynamic decode(http.Response response) => _decode(response);

  dynamic _decode(http.Response response) {
    _check(response);
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  void _logResponse(http.Response response) {
    if (!_debugMode) return;

    final request = response.request;
    developer.log(
      '${request?.method ?? 'HTTP'} ${request?.url.path ?? ''} '
      '→ ${response.statusCode}',
      name: 'api',
    );
  }
}
