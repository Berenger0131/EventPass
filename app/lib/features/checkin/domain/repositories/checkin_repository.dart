import '../../../../core/utils/result.dart';
import '../entities/checkin_entities.dart';

abstract class CheckInRepository {
  Future<Result<CheckInResultEntity>> verifyScan({
    required String qrPayload,
    bool forceOffline = false,
  });

  Future<List<CheckInScanEntity>> getPendingOutbox();

  Future<Result<int>> syncOutbox();

  Future<void> clearSyncedOutbox();
}
