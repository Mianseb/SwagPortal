import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import 'user.dart';

abstract interface class AuthRepository {
  Future<Either<Failure, User>> signIn({
    required String email,
    required String password,
  });
  Future<Either<Failure, User?>> currentUser();
  Future<Either<Failure, Unit>> signOut();
}
