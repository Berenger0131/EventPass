import 'package:equatable/equatable.dart';
import '../../domain/entities/checkin_entities.dart';

abstract class CheckInState extends Equatable {
  final bool isOfflineMode;
  final int pendingOutboxCount;

  const CheckInState({
    this.isOfflineMode = false,
    this.pendingOutboxCount = 0,
  });

  @override
  List<Object?> get props => [isOfflineMode, pendingOutboxCount];
}

class CheckInReady extends CheckInState {
  const CheckInReady({
    super.isOfflineMode,
    super.pendingOutboxCount,
  });
}

class CheckInProcessing extends CheckInState {
  const CheckInProcessing({
    super.isOfflineMode,
    super.pendingOutboxCount,
  });
}

class CheckInScanSuccess extends CheckInState {
  final CheckInResultEntity result;

  const CheckInScanSuccess({
    required this.result,
    super.isOfflineMode,
    super.pendingOutboxCount,
  });

  @override
  List<Object?> get props => [result, isOfflineMode, pendingOutboxCount];
}

class CheckInScanError extends CheckInState {
  final String message;
  final String? code;

  const CheckInScanError({
    required this.message,
    this.code,
    super.isOfflineMode,
    super.pendingOutboxCount,
  });

  @override
  List<Object?> get props => [message, code, isOfflineMode, pendingOutboxCount];
}

class CheckInSyncing extends CheckInState {
  const CheckInSyncing({
    super.isOfflineMode,
    super.pendingOutboxCount,
  });
}

class CheckInSyncCompleted extends CheckInState {
  final int syncedCount;
  final List<CheckInScanEntity> outbox;

  const CheckInSyncCompleted({
    required this.syncedCount,
    required this.outbox,
    super.isOfflineMode,
    super.pendingOutboxCount,
  });

  @override
  List<Object?> get props =>
      [syncedCount, outbox, isOfflineMode, pendingOutboxCount];
}

class CheckInOutboxLoaded extends CheckInState {
  final List<CheckInScanEntity> outbox;

  const CheckInOutboxLoaded({
    required this.outbox,
    super.isOfflineMode,
    super.pendingOutboxCount,
  });

  @override
  List<Object?> get props => [outbox, isOfflineMode, pendingOutboxCount];
}
