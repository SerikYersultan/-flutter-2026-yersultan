import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../env.dart';
import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    this.host = Env.host,
    this._store,
    this.onUnauthorized,
  });

  factory ApiClient.createDefault({
    String host = Env.host,
    SecureStore? store,
    Future<void> Function()? onUnauthorized,
  }) {
    return ApiClient(
      http.Client(),
      host: host,
      store: store,
      onUnauthorized: onUnauthorized,
    );
  }

  final http.Client _client;
  final SecureStore? _store;
  final Future<void> Function()? onUnauthorized;
  final String host;

  void close() => _client.close();

  Future<http.Response> get(Uri uri) => _send('GET', uri);

  Future<http.Response> post(
    Uri uri, {
    required Map<String, String> headers,
    required String body,
  }) => _send('POST', uri, headers: headers, body: body);

  Future<http.Response> put(
    Uri uri, {
    required Map<String, String> headers,
    required String body,
  }) => _send('PUT', uri, headers: headers, body: body);

  Future<http.Response> delete(Uri uri) => _send('DELETE', uri);

  Future<http.Response> _send(
    String method,
    Uri uri, {
    Map<String, String> headers = const {},
    String? body,
  }) async {
    final timer = Stopwatch()..start();
    int? status;
    try {
      final request = http.Request(method, uri);
      request.headers.addAll({
        'Accept': 'application/json',
        ...headers,
        if (await _store?.readToken() case final token?)
          'Authorization': 'Bearer $token',
      });
      if (body != null) request.body = body;
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
      status = response.statusCode;
      if (status == 401) await onUnauthorized?.call();
      check(response);
      return response;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      if (kDebugMode) {
        log(
          '$method ${uri.path} → ${status ?? 'offline'} (${timer.elapsedMilliseconds} ms)',
          name: 'api',
        );
      }
    }
  }

  void check(http.Response response) {
    switch (response.statusCode) {
      case 401:
        throw const UnauthorizedException();
      case 404:
        throw const NotFoundException();
      case >= 500:
        throw ServerException(response.statusCode);
      case >= 400:
        throw ClientException(response.statusCode);
    }
  }

  Object? decode(http.Response response) {
    check(response);
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }
}
