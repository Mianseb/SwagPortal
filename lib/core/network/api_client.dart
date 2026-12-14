import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

/// Reusable HTTP layer reserved for future authorised backend integrations.
///
/// No feature currently calls this client. Add endpoint-specific data sources
/// later and keep all transport concerns in this class.
final class ApiClient {
  ApiClient(this._client);

  final http.Client _client;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) => _send('GET', path, queryParameters: queryParameters, headers: headers);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, Object?>? body,
    Map<String, String>? headers,
  }) => _send('POST', path, body: body, headers: headers);

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, Object?>? body,
    Map<String, String>? headers,
  }) => _send('PUT', path, body: body, headers: headers);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, Object?>? body,
    Map<String, String>? headers,
  }) => _send('PATCH', path, body: body, headers: headers);

  Future<Map<String, dynamic>> delete(
    String path, {
    Map<String, String>? headers,
  }) => _send('DELETE', path, headers: headers);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, Object?>? body,
    Map<String, String>? queryParameters,
    Map<String, String>? headers,
  }) async {
    final baseUrl = ApiConfig.baseUrl.trim();
    if (baseUrl.isEmpty) {
      throw const ApiException(
        message: 'API base URL has not been configured.',
        code: 'api_not_configured',
      );
    }

    final normalizedBase = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$normalizedBase$normalizedPath')
        .replace(queryParameters: queryParameters);
    final requestHeaders = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json; charset=utf-8',
      ...?headers,
    };

    try {
      late final http.Response response;
      final encodedBody = body == null ? null : jsonEncode(body);
      switch (method) {
        case 'GET':
          response = await _client
              .get(uri, headers: requestHeaders)
              .timeout(ApiConfig.requestTimeout);
        case 'POST':
          response = await _client
              .post(uri, headers: requestHeaders, body: encodedBody)
              .timeout(ApiConfig.requestTimeout);
        case 'PUT':
          response = await _client
              .put(uri, headers: requestHeaders, body: encodedBody)
              .timeout(ApiConfig.requestTimeout);
        case 'PATCH':
          response = await _client
              .patch(uri, headers: requestHeaders, body: encodedBody)
              .timeout(ApiConfig.requestTimeout);
        case 'DELETE':
          response = await _client
              .delete(uri, headers: requestHeaders)
              .timeout(ApiConfig.requestTimeout);
        default:
          throw ApiException(
            message: 'Unsupported HTTP method: $method',
            code: 'unsupported_method',
          );
      }

      debugPrint('[API] $method $path -> HTTP ${response.statusCode}');
      final decoded = _decode(response);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message =
            _serverMessage(decoded) ?? _statusMessage(response.statusCode);
        throw ApiException(
          message: message,
          statusCode: response.statusCode,
          code: 'http_${response.statusCode}',
        );
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        message: 'The request timed out.',
        code: 'timeout',
      );
    } on SocketException {
      throw const ApiException(
        message: 'No internet connection.',
        code: 'no_internet',
      );
    } on http.ClientException {
      throw const ApiException(
        message: 'Unable to connect to the server.',
        code: 'connection',
      );
    } on FormatException {
      throw const ApiException(
        message: 'The server returned an invalid response.',
        code: 'invalid_response',
      );
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return <String, dynamic>{};
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException('Expected a JSON object response.');
  }

  String? _serverMessage(Map<String, dynamic> json) {
    final value = json['message'] ?? json['error'];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  String _statusMessage(int status) => switch (status) {
    400 => 'The request was invalid.',
    401 => 'Authentication is required.',
    403 => 'You do not have permission to perform this action.',
    404 => 'The requested resource was not found.',
    408 => 'The request timed out.',
    429 => 'Too many requests. Please try again later.',
    >= 500 => 'The server is temporarily unavailable.',
    _ => 'The request failed (HTTP $status).',
  };

  void close() => _client.close();
}
