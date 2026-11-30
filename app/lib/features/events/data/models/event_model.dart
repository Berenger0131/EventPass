import '../../domain/entities/event_entity.dart';

class EventModel extends EventEntity {
  const EventModel({
    required super.id,
    required super.clubId,
    required super.clubName,
    super.clubLogoUrl,
    required super.title,
    required super.description,
    required super.venue,
    required super.category,
    required super.startDate,
    required super.endDate,
    required super.capacity,
    required super.registeredCount,
    required super.checkedInCount,
    required super.status,
    super.doorStaffIds,
    super.waitingListCount,
    super.imageUrl,
    super.galleryUrls,
    super.price,
    super.speakers,
    super.organizerContact,
    super.termsAndConditions,
    super.createdBy,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    String clubId = '';
    String clubName = 'Club Campus';
    String? clubLogoUrl;

    if (json['clubId'] is Map) {
      final clubObj = json['clubId'] as Map;
      clubId = (clubObj['_id'] ?? clubObj['id'] ?? '').toString();
      clubName =
          (clubObj['name'] ?? json['clubName'] ?? 'Club Campus').toString();
      clubLogoUrl = clubObj['logoUrl'] as String?;
    } else if (json['clubId'] != null) {
      clubId = json['clubId'].toString();
      if (json['clubName'] != null) {
        clubName = json['clubName'].toString();
      }
    }

    final waitingListRaw = json['waitingList'];
    final int waitingCount = waitingListRaw is List ? waitingListRaw.length : 0;

    final doorStaffRaw = json['doorStaffIds'];
    final List<String> doorStaffIds = [];
    if (doorStaffRaw is List) {
      for (final item in doorStaffRaw) {
        if (item is Map<String, dynamic>) {
          doorStaffIds.add((item['_id'] ?? item['id'] ?? '').toString());
        } else if (item != null) {
          doorStaffIds.add(item.toString());
        }
      }
    }

    final galleryRaw = json['galleryUrls'];
    final List<String> galleryUrls = [];
    if (galleryRaw is List) {
      for (final g in galleryRaw) {
        if (g != null && g.toString().isNotEmpty) {
          galleryUrls.add(g.toString());
        }
      }
    }

    final speakersRaw = json['speakers'];
    final List<String> speakers = [];
    if (speakersRaw is List) {
      for (final s in speakersRaw) {
        if (s != null && s.toString().isNotEmpty) {
          speakers.add(s.toString());
        }
      }
    }

    String? createdBy;
    if (json['createdBy'] is Map) {
      final creator = json['createdBy'] as Map;
      createdBy = (creator['_id'] ?? creator['id'])?.toString();
    } else if (json['createdBy'] != null) {
      createdBy = json['createdBy'].toString();
    }

    return EventModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      clubId: clubId,
      clubName: clubName,
      clubLogoUrl: clubLogoUrl,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      venue: (json['venue'] ?? '').toString(),
      category: (json['category'] ?? 'Général').toString(),
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'].toString())
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'].toString())
          : DateTime.now().add(const Duration(hours: 2)),
      capacity: (json['capacity'] as num?)?.toInt() ?? 100,
      registeredCount: (json['registeredCount'] as num?)?.toInt() ?? 0,
      checkedInCount: (json['checkedInCount'] as num?)?.toInt() ?? 0,
      status: (json['status'] ?? 'published').toString(),
      doorStaffIds: doorStaffIds,
      waitingListCount: waitingCount,
      imageUrl: json['imageUrl'] as String?,
      galleryUrls: galleryUrls,
      price: (json['price'] as num?)?.toInt() ?? 0,
      speakers: speakers,
      organizerContact: json['organizerContact'] as String?,
      termsAndConditions: json['termsAndConditions'] as String?,
      createdBy: createdBy,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'clubId': clubId,
        'clubName': clubName,
        'clubLogoUrl': clubLogoUrl,
        'title': title,
        'description': description,
        'venue': venue,
        'category': category,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'capacity': capacity,
        'registeredCount': registeredCount,
        'checkedInCount': checkedInCount,
        'status': status,
        'doorStaffIds': doorStaffIds,
        'waitingListCount': waitingListCount,
        if (imageUrl != null) 'imageUrl': imageUrl,
        'galleryUrls': galleryUrls,
        'price': price,
        'speakers': speakers,
        if (organizerContact != null) 'organizerContact': organizerContact,
        if (termsAndConditions != null)
          'termsAndConditions': termsAndConditions,
        if (createdBy != null) 'createdBy': createdBy,
      };
}
