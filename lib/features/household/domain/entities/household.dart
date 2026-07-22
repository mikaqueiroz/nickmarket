class HouseholdMember {
  const HouseholdMember({
    required this.uid,
    required this.displayName,
    required this.role,
    this.photoUrl,
  });

  final String uid;
  final String displayName;
  final String role; // 'admin' | 'member'
  final String? photoUrl;
}

class Household {
  const Household({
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
  final List<HouseholdMember> members;
  final String inviteCode;
}
