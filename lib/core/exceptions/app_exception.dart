abstract class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiException extends AppException {
  const ApiException(super.message, [super.statusCode]);
}

class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection']);
}

class ParseException extends AppException {
  const ParseException([super.message = 'Failed to parse data']);
}

class ServerException extends AppException {
  const ServerException(super.message, [super.statusCode]);
}
