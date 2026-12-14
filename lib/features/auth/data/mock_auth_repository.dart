import 'package:fpdart/fpdart.dart';

import '../../../core/error/failure.dart';
import '../../../core/storage/secure_session_storage.dart';
import '../domain/auth_repository.dart';
import '../domain/user.dart';

final class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._storage);

  final SecureSessionStorage _storage;

  static const _employee = User(
    id: 'employee-001',
    username: 'misamiua',
    displayName: 'Mian Sami Ullah',
    role: 'employee',
    jobTitle: 'FC Associate I',
    site: 'SNN5 - FC (Dublin, IE)',
  );

  static const _operator = User(
    id: 'operator-001',
    username: 'misamiua',
    displayName: 'Mian Sami Ullah',
    role: 'operator',
    jobTitle: 'FC Associate I',
    site: 'SNN5 - FC (Dublin, IE)',
  );

  @override
  Future<Either<Failure, User>> signIn({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.isEmpty) {
      return const Left(ValidationFailure('Email and password are required.'));
    }
    final operator = email.trim().toLowerCase().startsWith('company');
    await _storage.writeToken(
      operator ? 'mock-operator-token' : 'mock-session-token',
    );
    return Right(operator ? _operator : _employee);
  }

  @override
  Future<Either<Failure, User?>> currentUser() async {
    final token = await _storage.readToken();
    if (token == null) return const Right(null);
    return Right(token == 'mock-operator-token' ? _operator : _employee);
  }

  @override
  Future<Either<Failure, Unit>> signOut() async {
    await _storage.clear();
    return const Right(unit);
  }
}
