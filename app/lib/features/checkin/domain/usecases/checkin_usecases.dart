import '../../../../core/utils/result.dart';
import '../entities/checkin_entities.dart';
import '../repositories/checkin_repository.dart';

class VerifyCheckInUseCase {
  final CheckInRepository _repository;
  VerifyCheckInUseCase(this._repository);

  Future<Result<CheckInResultEntity>> call({
    required String qrPayload,
    bool forceOffline = false,
  }) {
    return _repository.verifyScan(
        qrPayload: qrPayload, forceOffline: forceOffline);
  }
}

class SyncOutboxUseCase {
  final CheckInRepository _repository;
  SyncOutboxUseCase(this._repository);

  Future<Result<int>> call() {
    return _repository.syncOutbox();
  }
}

class GetPendingOutboxUseCase {
  final CheckInRepository _repository;
  GetPendingOutboxUseCase(this._repository);

  Future<List<CheckInScanEntity>> call() {
    return _repository.getPendingOutbox();
  }
}

class ClearSyncedOutboxUseCase {
  final CheckInRepository _repository;
  ClearSyncedOutboxUseCase(this._repository);

  Future<void> call() {
    return _repository.clearSyncedOutbox();
  }
}
