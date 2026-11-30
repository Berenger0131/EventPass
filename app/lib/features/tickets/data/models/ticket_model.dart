import '../../domain/entities/ticket_entity.dart';

class TicketModel extends TicketEntity {
  const TicketModel({
    required super.id,
    required super.ticketNumber,
    required super.eventId,
    required super.eventTitle,
    super.eventStartDate,
    super.eventVenue,
    required super.userId,
    required super.status,
    required super.qrPayload,
    required super.signature,
    super.paymentMethod,
    super.paymentReference,
    required super.createdAt,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    String eventId = '';
    String eventTitle = 'Événement Campus';
    DateTime? eventStartDate;
    String? eventVenue;

    if (json['eventId'] is Map<String, dynamic>) {
      final evObj = json['eventId'] as Map<String, dynamic>;
      eventId = (evObj['_id'] ?? evObj['id'] ?? '').toString();
      eventTitle = (evObj['title'] ?? 'Événement Campus').toString();
      if (evObj['startDate'] != null) {
        eventStartDate = DateTime.tryParse(evObj['startDate'].toString());
      }
      eventVenue = evObj['venue']?.toString();
    } else if (json['eventId'] != null) {
      eventId = json['eventId'].toString();
    }

    return TicketModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      ticketNumber: (json['ticketNumber'] ?? '').toString(),
      eventId: eventId,
      eventTitle: eventTitle,
      eventStartDate: eventStartDate,
      eventVenue: eventVenue,
      userId: (json['userId'] ?? '').toString(),
      status:
          TicketStatusEnum.fromString((json['status'] ?? 'issued').toString()),
      qrPayload: (json['qrPayload'] ?? '').toString(),
      signature: (json['signature'] ?? '').toString(),
      paymentMethod: json['paymentMethod']?.toString(),
      paymentReference: json['paymentReference']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ticketNumber': ticketNumber,
        'eventId': eventId,
        'eventTitle': eventTitle,
        'eventStartDate': eventStartDate?.toIso8601String(),
        'eventVenue': eventVenue,
        'userId': userId,
        'status': status.name,
        'qrPayload': qrPayload,
        'signature': signature,
        'createdAt': createdAt.toIso8601String(),
      };
}
