import 'package:equatable/equatable.dart';

enum TicketStatusEnum {
  issued,
  used,
  cancelled;

  static TicketStatusEnum fromString(String val) {
    switch (val.toLowerCase()) {
      case 'used':
        return TicketStatusEnum.used;
      case 'cancelled':
        return TicketStatusEnum.cancelled;
      case 'issued':
      default:
        return TicketStatusEnum.issued;
    }
  }

  String get displayName {
    switch (this) {
      case TicketStatusEnum.issued:
        return 'Valide';
      case TicketStatusEnum.used:
        return 'Utilisé';
      case TicketStatusEnum.cancelled:
        return 'Annulé';
    }
  }
}

class TicketEntity extends Equatable {
  final String id;
  final String ticketNumber;
  final String eventId;
  final String eventTitle;
  final DateTime? eventStartDate;
  final String? eventVenue;
  final String userId;
  final TicketStatusEnum status;
  final String qrPayload;
  final String signature;
  final String? paymentMethod;
  final String? paymentReference;
  final DateTime createdAt;

  const TicketEntity({
    required this.id,
    required this.ticketNumber,
    required this.eventId,
    required this.eventTitle,
    this.eventStartDate,
    this.eventVenue,
    required this.userId,
    required this.status,
    required this.qrPayload,
    required this.signature,
    this.paymentMethod,
    this.paymentReference,
    required this.createdAt,
  });

  bool get isIssued => status == TicketStatusEnum.issued;
  bool get isUsed => status == TicketStatusEnum.used;
  bool get isCancelled => status == TicketStatusEnum.cancelled;

  String? get formattedPaymentMethod {
    if (paymentMethod == null) return null;
    switch (paymentMethod) {
      case 'wave':
        return 'Wave Money 🌊';
      case 'orange_money':
        return 'Orange Money 🍊';
      case 'mtn_momo':
        return 'MTN MoMo 💛';
      case 'moov_money':
        return 'Moov Money 🔵';
      case 'mobile_money':
        return 'Mobile Money 📱';
      case 'card':
        return 'Carte bancaire (Visa/MC) 💳';
      case 'gim_uemoa':
        return 'GIM-UEMOA 🌐';
      case 'apple_pay':
        return 'Apple Pay 🍏';
      case 'google_pay':
        return 'Google Pay 🟢';
      case 'campus_desk':
      case 'cash':
        return 'Guichet Campus / Sur place 🏫';
      case 'bank':
        return 'Virement bancaire 🏛️';
      default:
        return paymentMethod;
    }
  }

  @override
  List<Object?> get props => [
        id,
        ticketNumber,
        eventId,
        eventTitle,
        eventStartDate,
        eventVenue,
        userId,
        status,
        qrPayload,
        signature,
        paymentMethod,
        paymentReference,
        createdAt,
      ];
}
