import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  final String message;

  const Failure({required this.message});

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure({required super.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'No internet connection. Check your network and try again.'});
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({super.message = 'Request timed out. Tap retry to try again.'});
}

class CacheFailure extends Failure {
  const CacheFailure({super.message = 'Could not save data locally.'});
}
