import '../../../../core/network/api_client.dart';
import 'package:event_pass/features/organizer/domain/entities/organizer_entities.dart';

abstract class OrganizerRemoteDataSource {
  Future<EventStatsEntity> getEventStats(String eventId);
  Future<List<ClubEntity>> getClubs();
  Future<ClubEntity> updateClubVerification(String clubId, bool isVerified);
  Future<ClubEntity> createClub({
    required String name,
    required String description,
    required String category,
    String? logoUrl,
  });
  Future<void> deleteClub(String clubId);
}

class OrganizerRemoteDataSourceImpl implements OrganizerRemoteDataSource {
  final ApiClient _apiClient;

  OrganizerRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  @override
  Future<EventStatsEntity> getEventStats(String eventId) async {
    final response = await _apiClient.get('/dashboard/events/$eventId/stats');
    final data = response.data as Map<String, dynamic>;
    final ev = data['event'] as Map<String, dynamic>;
    final stats = data['stats'] as Map<String, dynamic>;

    return EventStatsEntity(
      eventId: (ev['_id'] ?? eventId).toString(),
      title: (ev['title'] ?? '').toString(),
      capacity: (ev['capacity'] as num?)?.toInt() ?? 0,
      registeredCount: (ev['registeredCount'] as num?)?.toInt() ?? 0,
      checkedInCount: (ev['checkedInCount'] as num?)?.toInt() ?? 0,
      waitingListCount: (ev['waitingListCount'] as num?)?.toInt() ?? 0,
      spotsLeft: (ev['spotsLeft'] as num?)?.toInt() ?? 0,
      totalTickets: (stats['totalTickets'] as num?)?.toInt() ?? 0,
      activeTickets: (stats['activeTickets'] as num?)?.toInt() ?? 0,
      cancelledTickets: (stats['cancelledTickets'] as num?)?.toInt() ?? 0,
      checkInRate: (stats['checkInRate'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<List<ClubEntity>> getClubs() async {
    final response = await _apiClient.get('/clubs');
    final data = response.data as Map<String, dynamic>;
    final list = data['clubs'] as List<dynamic>? ?? [];

    return list.map((c) {
      final map = c as Map<String, dynamic>;
      return ClubEntity(
        id: (map['_id'] ?? map['id'] ?? '').toString(),
        name: (map['name'] ?? '').toString(),
        description: (map['description'] ?? '').toString(),
        category: (map['category'] ?? 'social').toString(),
        logoUrl: map['logoUrl'] as String?,
        ownerId: (map['ownerId'] ?? '').toString(),
        isVerified: map['isVerified'] as bool? ?? false,
      );
    }).toList();
  }

  @override
  Future<ClubEntity> updateClubVerification(
      String clubId, bool isVerified) async {
    final response = await _apiClient.patch('/clubs/$clubId', data: {
      'isVerified': isVerified,
    });
    final data = response.data as Map<String, dynamic>;
    final map = data['club'] as Map<String, dynamic>;

    return ClubEntity(
      id: (map['_id'] ?? map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      category: (map['category'] ?? 'social').toString(),
      logoUrl: map['logoUrl'] as String?,
      ownerId: (map['ownerId'] ?? '').toString(),
      isVerified: map['isVerified'] as bool? ?? false,
    );
  }

  @override
  Future<ClubEntity> createClub({
    required String name,
    required String description,
    required String category,
    String? logoUrl,
  }) async {
    final response = await _apiClient.post('/clubs', data: {
      'name': name,
      'description': description,
      'category': category,
      if (logoUrl != null && logoUrl.isNotEmpty) 'logoUrl': logoUrl,
    });
    final data = response.data as Map<String, dynamic>;
    final map = data['club'] as Map<String, dynamic>;

    return ClubEntity(
      id: (map['_id'] ?? map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      category: (map['category'] ?? 'social').toString(),
      logoUrl: map['logoUrl'] as String?,
      ownerId: (map['ownerId'] ?? '').toString(),
      isVerified: map['isVerified'] as bool? ?? false,
    );
  }

  @override
  Future<void> deleteClub(String clubId) async {
    await _apiClient.delete('/clubs/$clubId');
  }
}
