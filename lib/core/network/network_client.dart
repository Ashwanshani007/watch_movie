import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../exceptions/app_exception.dart';

abstract class INetworkClient {
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParameters,
  });
}

class NetworkClient implements INetworkClient {
  final http.Client _client;
  final String _baseUrl;
  final Map<String, String> _defaultHeaders;

  NetworkClient({
    http.Client? client,
    String? baseUrl,
    Map<String, String>? defaultHeaders,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConstants.baseUrl,
        _defaultHeaders = defaultHeaders ??
            {
              'Authorization': 'Bearer ${ApiConstants.bearerToken}',
              'accept': 'application/json',
            };

  @override
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl$endpoint').replace(
        queryParameters: queryParameters,
      );

      final response = await _client.get(uri, headers: _defaultHeaders);

      return _handleResponse(response);
    } on http.ClientException {
      throw const NetworkException();
    } catch (e) {
      if (e is AppException) rethrow;
      throw ApiException(e.toString());
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = json.decode(response.body) as Map<String, dynamic>;

    if (body.containsKey('success') && body['success'] == false) {
      final statusMessage = body['status_message'] as String? ?? 'Unknown error';
      final errorStatusCode = body['status_code'] as int? ?? statusCode;
      throw ServerException(statusMessage, errorStatusCode);
    }

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    } else {
      final errorMessage = body['status_message'] as String? ??
          'Request failed with status: $statusCode';
      throw ServerException(errorMessage, statusCode);
    }
  }

  void dispose() {
    _client.close();
  }
}
