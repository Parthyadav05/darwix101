class AppServerException implements Exception {
  final String message;
  final int? statusCode;

  const AppServerException({required this.message, this.statusCode});

  @override
  String toString() => 'AppServerException: $message';
}

class CacheException implements Exception {
  final String message;

  const CacheException({required this.message});

  @override
  String toString() => 'CacheException: $message';
}

class NetworkException implements Exception {
  final String message;

  const NetworkException({this.message = 'No internet connection'});

  @override
  String toString() => 'NetworkException: $message';
}
