import 'package:equatable/equatable.dart';

class EventEntity extends Equatable {
  final String id;
  final String clubId;
  final String clubName;
  final String? clubLogoUrl;
  final String title;
  final String description;
  final String venue;
  final String category;
  final DateTime startDate;
  final DateTime endDate;
  final int capacity;
  final int registeredCount;
  final int checkedInCount;
  final String status;
  final List<String> doorStaffIds;
  final int waitingListCount;
  final String? imageUrl;
  final List<String> galleryUrls;
  final int price;
  final List<String> speakers;
  final String? organizerContact;
  final String? termsAndConditions;
  final String? createdBy;

  const EventEntity({
    required this.id,
    required this.clubId,
    required this.clubName,
    this.clubLogoUrl,
    required this.title,
    required this.description,
    required this.venue,
    required this.category,
    required this.startDate,
    required this.endDate,
    required this.capacity,
    required this.registeredCount,
    required this.checkedInCount,
    required this.status,
    this.doorStaffIds = const [],
    this.waitingListCount = 0,
    this.imageUrl,
    this.galleryUrls = const [],
    this.price = 0,
    this.speakers = const [],
    this.organizerContact,
    this.termsAndConditions,
    this.createdBy,
  });

  bool get isFull => registeredCount >= capacity;
  int get remainingSpots => (capacity - registeredCount).clamp(0, capacity);
  double get occupancyRate =>
      capacity > 0 ? (registeredCount / capacity).clamp(0.0, 1.0) : 0.0;
  bool get isUpcoming => startDate.isAfter(DateTime.now());

  String get formattedPrice => price > 0 ? '$price F CFA' : 'Entrée Gratuite';

  /// Fallback curated image matching category strictly if organizer has not uploaded one yet
  String get effectiveImageUrl {
    if (imageUrl != null && imageUrl!.trim().isNotEmpty) {
      return imageUrl!;
    }
    switch (category.toLowerCase()) {
      case 'concert':
        return 'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?w=800&q=80';
      case 'soiree':
      case 'soirée':
        return 'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=800&q=80';
      case 'conference':
      case 'conférence':
        return 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=800&q=80';
      case 'sport':
        return 'https://images.unsplash.com/photo-1508098682722-e99c43a406b2?w=800&q=80';
      case 'festival':
        return 'https://images.unsplash.com/photo-1533174072545-7a4b6ad7a6c3?w=800&q=80';
      case 'formation':
      case 'technology':
        return 'https://images.unsplash.com/photo-1531482615713-2afd69097998?w=800&q=80';
      case 'ceremonie':
      case 'cérémonie':
        return 'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?w=800&q=80';
      default:
        return 'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=800&q=80';
    }
  }

  @override
  List<Object?> get props => [
        id,
        clubId,
        clubName,
        clubLogoUrl,
        title,
        description,
        venue,
        category,
        startDate,
        endDate,
        capacity,
        registeredCount,
        checkedInCount,
        status,
        doorStaffIds,
        waitingListCount,
        imageUrl,
        galleryUrls,
        price,
        speakers,
        organizerContact,
        termsAndConditions,
        createdBy,
      ];
}
