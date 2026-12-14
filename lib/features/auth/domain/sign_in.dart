import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import 'auth_repository.dart';
import 'user.dart';

final class SignIn {
  const SignIn(this._repository);
  final AuthRepository _repository;
  Future<Either<Failure, User>> call({
    required String email,
    required String password,
  }) => _repository.signIn(email: email, password: password);
}
