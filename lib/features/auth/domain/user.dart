import 'package:equatable/equatable.dart';

final class User extends Equatable {
  const User({
    required this.id,
    required this.displayName,
    required this.role,
    this.username = '',
    this.jobTitle = '',
    this.site = '',
    this.managerName = '',
  });

  final String id;
  final String displayName;
  final String role;
  final String username;
  final String jobTitle;
  final String site;
  final String managerName;

  bool get isOperator => role == 'operator';
  String get firstName => displayName.trim().split(' ').first;

  @override
  List<Object?> get props => [
    id,
    displayName,
    role,
    username,
    jobTitle,
    site,
    managerName,
  ];
}
