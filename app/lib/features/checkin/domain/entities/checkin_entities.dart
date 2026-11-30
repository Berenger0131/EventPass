import 'package:equatable/equatable.dart';

class CheckInScanEntity extends Equatable {
  final String id;
  final String qrPayload;
  final String ticketNumber;
  final String eventId;
  final String attendeeId;
  final DateTime deviceTimestamp;
  final bool isSynced;
  final String? syncError;

  const CheckInScanEntity({
    required this.id,
    required this.qrPayload,
    required this.ticketNumber,
    required this.eventId,
    required this.attendeeId,
    required this.deviceTimestamp,
    this.isSynced = false,
    this.syncError,
  });

  CheckInScanEntity copyWith({
    bool? isSynced,
    String? syncError,
  }) {
    return CheckInScanEntity(
      id: id,
      qrPayload: qrPayload,
      ticketNumber: ticketNumber,
      eventId: eventId,
      attendeeId: attendeeId,
      deviceTimestamp: deviceTimestamp,
      isSynced: isSynced ?? this.isSynced,
      syncError: syncError ?? this.syncError,
    );
  }

  @override
  List<Object?> get props => [
        id,
        qrPayload,
        ticketNumber,
        eventId,
        attendeeId,
        deviceTimestamp,
        isSynced,
        syncError,
      ];
}

class CheckInResultEntity extends Equatable {
  final bool isValid;
  final String message;
  final String ticketNumber;
  final bool isOffline;
  final String status; // 'success' | 'already_used' | 'invalid' | 'error'

  const CheckInResultEntity({
    required this.isValid,
    required this.message,
    required this.ticketNumber,
    required this.isOffline,
    required this.status,
  });

  @override
  List<Object?> get props =>
      [isValid, message, ticketNumber, isOffline, status];
}
