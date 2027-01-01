import 'package:levelup/domain/enums.dart';

/// The trace of a row removed for good, so that a sync can remove it from the
/// other devices instead of bringing it back.
class Deletion {
  const Deletion({
    required this.entity,
    required this.entityId,
    required this.deletedAt,
  });

  final DeletedEntity entity;
  final String entityId;
  final DateTime deletedAt;

  @override
  bool operator ==(Object other) =>
      other is Deletion &&
      other.entity == entity &&
      other.entityId == entityId &&
      other.deletedAt == deletedAt;

  @override
  int get hashCode => Object.hash(entity, entityId, deletedAt);
}
