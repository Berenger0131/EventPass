import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/utils/result.dart';
import '../../domain/usecases/checkin_usecases.dart';
import 'checkin_event.dart';
import 'checkin_state.dart';

class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
  final VerifyCheckInUseCase _verifyCheckInUseCase;
  final SyncOutboxUseCase _syncOutboxUseCase;
  final GetPendingOutboxUseCase _getPendingOutboxUseCase;
  final ClearSyncedOutboxUseCase _clearSyncedOutboxUseCase;

  bool _isOfflineMode = false;

  CheckInBloc({
    required VerifyCheckInUseCase verifyCheckInUseCase,
    required SyncOutboxUseCase syncOutboxUseCase,
    required GetPendingOutboxUseCase getPendingOutboxUseCase,
    required ClearSyncedOutboxUseCase clearSyncedOutboxUseCase,
  })  : _verifyCheckInUseCase = verifyCheckInUseCase,
        _syncOutboxUseCase = syncOutboxUseCase,
        _getPendingOutboxUseCase = getPendingOutboxUseCase,
        _clearSyncedOutboxUseCase = clearSyncedOutboxUseCase,
        super(const CheckInReady()) {
    on<CheckInScanSubmitted>(_onScanSubmitted);
    on<CheckInOfflineModeToggled>(_onOfflineModeToggled);
    on<CheckInOutboxLoadRequested>(_onOutboxLoadRequested);
    on<CheckInOutboxSyncRequested>(_onOutboxSyncRequested);
    on<CheckInClearSyncedRequested>(_onClearSyncedRequested);
    on<CheckInResetScanState>(_onResetScanState);

    // Initial outbox count check
    add(const CheckInOutboxLoadRequested());
  }

  Future<int> _getPendingCount() async {
    final list = await _getPendingOutboxUseCase();
    return list.where((i) => !i.isSynced).length;
  }

  Future<void> _onOfflineModeToggled(
    CheckInOfflineModeToggled event,
    Emitter<CheckInState> emit,
  ) async {
    _isOfflineMode = event.isOffline;
    final count = await _getPendingCount();
    emit(
        CheckInReady(isOfflineMode: _isOfflineMode, pendingOutboxCount: count));
  }

  Future<void> _onResetScanState(
    CheckInResetScanState event,
    Emitter<CheckInState> emit,
  ) async {
    final count = await _getPendingCount();
    emit(
        CheckInReady(isOfflineMode: _isOfflineMode, pendingOutboxCount: count));
  }

  Future<void> _onScanSubmitted(
    CheckInScanSubmitted event,
    Emitter<CheckInState> emit,
  ) async {
    final count = await _getPendingCount();
    emit(CheckInProcessing(
        isOfflineMode: _isOfflineMode, pendingOutboxCount: count));

    final result = await _verifyCheckInUseCase(
      qrPayload: event.qrPayload,
      forceOffline: _isOfflineMode,
    );

    final updatedCount = await _getPendingCount();

    switch (result) {
      case Success(:final data):
        emit(CheckInScanSuccess(
          result: data,
          isOfflineMode: _isOfflineMode,
          pendingOutboxCount: updatedCount,
        ));
      case Failure(:final message, :final code):
        emit(CheckInScanError(
          message: message,
          code: code,
          isOfflineMode: _isOfflineMode,
          pendingOutboxCount: updatedCount,
        ));
    }
  }

  Future<void> _onOutboxLoadRequested(
    CheckInOutboxLoadRequested event,
    Emitter<CheckInState> emit,
  ) async {
    final list = await _getPendingOutboxUseCase();
    final count = list.where((i) => !i.isSynced).length;
    emit(CheckInOutboxLoaded(
      outbox: list,
      isOfflineMode: _isOfflineMode,
      pendingOutboxCount: count,
    ));
  }

  Future<void> _onOutboxSyncRequested(
    CheckInOutboxSyncRequested event,
    Emitter<CheckInState> emit,
  ) async {
    final count = await _getPendingCount();
    emit(CheckInSyncing(
        isOfflineMode: _isOfflineMode, pendingOutboxCount: count));

    final result = await _syncOutboxUseCase();
    final list = await _getPendingOutboxUseCase();
    final remainingCount = list.where((i) => !i.isSynced).length;

    switch (result) {
      case Success(:final data):
        emit(CheckInSyncCompleted(
          syncedCount: data,
          outbox: list,
          isOfflineMode: _isOfflineMode,
          pendingOutboxCount: remainingCount,
        ));
      case Failure(:final message):
        emit(CheckInScanError(
          message: message,
          isOfflineMode: _isOfflineMode,
          pendingOutboxCount: remainingCount,
        ));
    }
  }

  Future<void> _onClearSyncedRequested(
    CheckInClearSyncedRequested event,
    Emitter<CheckInState> emit,
  ) async {
    await _clearSyncedOutboxUseCase();
    add(const CheckInOutboxLoadRequested());
  }
}
