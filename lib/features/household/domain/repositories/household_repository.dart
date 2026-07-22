import '../../../../core/error/result.dart';
import '../entities/household.dart';

abstract class HouseholdRepository {
  /// Households dos quais [uid] é membro, em tempo real.
  Stream<List<Household>> watchUserHouseholds(String uid);

  Stream<Household?> watchHousehold(String householdId);

  Future<Result<Household>> createHousehold({
    required String name,
    required String ownerUid,
    required String ownerDisplayName,
    String? ownerPhotoUrl,
  });

  Future<Result<Household>> joinViaInviteCode(
    String inviteCode, {
    required String uid,
    required String displayName,
    String? photoUrl,
  });

  Future<Result<void>> leaveHousehold(String householdId, {required String uid});
}
