final class UserDto {
  const UserDto({
    required this.id,
    required this.displayName,
    required this.role,
    this.managerName = '',
  });
  final String id;
  final String displayName;
  final String role;
  final String managerName;

  factory UserDto.fromMap(Map<String, Object?> map) => UserDto(
    id: map['id']! as String,
    displayName: map['displayName']! as String,
    role: map['role']! as String,
    managerName: map['managerName'] as String? ?? '',
  );
}
