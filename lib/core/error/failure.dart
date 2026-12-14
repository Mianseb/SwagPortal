import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'A network error occurred.']);
}

final class AuthenticationFailure extends Failure {
  const AuthenticationFailure([super.message = 'Authentication failed.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure([
    super.message = 'Please check the entered information.',
  ]);
}

final class InsufficientPointsFailure extends Failure {
  const InsufficientPointsFailure([super.message = 'Insufficient points.']);
}

final class OfflineFailure extends Failure {
  const OfflineFailure([super.message = 'This action is unavailable offline.']);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Something went wrong.']);
}
