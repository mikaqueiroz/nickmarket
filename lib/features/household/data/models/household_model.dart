import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/household.dart';

/// Espelha o schema de `households/{householdId}` documentado em
/// docs/firestore-schema.md — único lugar que sabe o formato exato do documento.
class HouseholdModel {
  const HouseholdModel({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.memberIds,
    required this.members,
    required this.inviteCode,
  });

  final String id;
  final String name;
  final String ownerId;
  final List<String> memberIds;
  final Map<String, dynamic> members;
  final String inviteCode;

  factory HouseholdModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return HouseholdModel(
      id: doc.id,
      name: data['name'] as String,
      ownerId: data['ownerId'] as String,
      memberIds: List<String>.from(data['memberIds'] as List),
      members: Map<String, dynamic>.from(data['members'] as Map),
      inviteCode: data['inviteCode'] as String,
    );
  }

  Household toEntity() {
    return Household(
      id: id,
      name: name,
      ownerId: ownerId,
      memberIds: memberIds,
      inviteCode: inviteCode,
      members: members.entries.map((entry) {
        final m = Map<String, dynamic>.from(entry.value as Map);
        return HouseholdMember(
          uid: entry.key,
          displayName: m['displayName'] as String? ?? '',
          role: m['role'] as String? ?? 'member',
          photoUrl: m['photoUrl'] as String?,
        );
      }).toList(),
    );
  }
}
