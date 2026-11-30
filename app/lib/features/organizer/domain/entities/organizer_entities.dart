import 'package:equatable/equatable.dart';

class ClubEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String category;
  final String? logoUrl;
  final String ownerId;
  final bool isVerified;

  const ClubEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    this.logoUrl,
    required this.ownerId,
    required this.isVerified,
  });

  @override
  List<Object?> get props =>
      [id, name, description, category, logoUrl, ownerId, isVerified];
}

class EventStatsEntity extends Equatable {
  final String eventId;
  final String title;
  final int capacity;
  final int registeredCount;
  final int checkedInCount;
  final int waitingListCount;
  final int spotsLeft;
  final int totalTickets;
  final int activeTickets;
  final int cancelledTickets;
  final int checkInRate; // percentage

  const EventStatsEntity({
    required this.eventId,
    required this.title,
    required this.capacity,
    required this.registeredCount,
    required this.checkedInCount,
    required this.waitingListCount,
    required this.spotsLeft,
    required this.totalTickets,
    required this.activeTickets,
    required this.cancelledTickets,
    required this.checkInRate,
  });

  @override
  List<Object?> get props => [
        eventId,
        title,
        capacity,
        registeredCount,
        checkedInCount,
        waitingListCount,
        spotsLeft,
        totalTickets,
        activeTickets,
        cancelledTickets,
        checkInRate,
      ];
}
