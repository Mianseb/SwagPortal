import '../../domain/user.dart';
import '../dto/user_dto.dart';

abstract final class UserMapper {
  static User toDomain(UserDto dto) => User(
    id: dto.id,
    displayName: dto.displayName,
    role: dto.role,
    managerName: dto.managerName,
  );
}
