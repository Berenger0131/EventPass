import '../../domain/entities/checkin_entities.dart';

class CheckInScanModel extends CheckInScanEntity {
  const CheckInScanModel({
    required super.id,
    required super.qrPayload,
    required super.ticketNumber,
    required super.eventId,
    required super.attendeeId,
    required super.deviceTimestamp,
    super.isSynced,
    super.syncError,
  });

  factory CheckInScanModel.fromJson(Map<String, dynamic> json) {
    return CheckInScanModel(
      id: (json['id'] ?? '').toString(),
      qrPayload: (json['qrPayload'] ?? '').toString(),
      ticketNumber: (json['ticketNumber'] ?? '').toString(),
      eventId: (json['eventId'] ?? '').toString(),
      attendeeId: (json['attendeeId'] ?? '').toString(),
      deviceTimestamp: json['deviceTimestamp'] != null
          ? DateTime.parse(json['deviceTimestamp'].toString())
          : DateTime.now(),
      isSynced: json['isSynced'] as bool? ?? false,
      syncError: json['syncError'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'qrPayload': qrPayload,
        'ticketNumber': ticketNumber,
        'eventId': eventId,
        'attendeeId': attendeeId,
        'deviceTimestamp': deviceTimestamp.toUtc().toIso8601String(),
        'isSynced': isSynced,
        'syncError': syncError,
      };
}
