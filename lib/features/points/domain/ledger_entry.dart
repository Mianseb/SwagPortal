import 'package:equatable/equatable.dart';

enum LedgerKind { orderDelivered, pointsAwarded, recognition }

final class LedgerEntry extends Equatable {
  const LedgerEntry({
    required this.id,
    required this.points,
    required this.createdAt,
    required this.title,
    required this.description,
    required this.kind,
  });

  final String id;

  /// Positive when earned, negative when spent.
  final int points;
  final DateTime createdAt;
  final String title;
  final String description;
  final LedgerKind kind;

  bool get isSpend => points < 0;

  @override
  List<Object?> get props => [id, points, createdAt, title, description, kind];
}
