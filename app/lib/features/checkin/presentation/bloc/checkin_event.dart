import 'package:equatable/equatable.dart';

abstract class CheckInEvent extends Equatable {
  const CheckInEvent();

  @override
  List<Object?> get props => [];
}

class CheckInScanSubmitted extends CheckInEvent {
  final String qrPayload;

  const CheckInScanSubmitted(this.qrPayload);

  @override
  List<Object?> get props => [qrPayload];
}

class CheckInOfflineModeToggled extends CheckInEvent {
  final bool isOffline;

  const CheckInOfflineModeToggled(this.isOffline);

  @override
  List<Object?> get props => [isOffline];
}

class CheckInOutboxLoadRequested extends CheckInEvent {
  const CheckInOutboxLoadRequested();
}

class CheckInOutboxSyncRequested extends CheckInEvent {
  const CheckInOutboxSyncRequested();
}

class CheckInClearSyncedRequested extends CheckInEvent {
  const CheckInClearSyncedRequested();
}

class CheckInResetScanState extends CheckInEvent {
  const CheckInResetScanState();
}
