import '../../../../core/network/api_client.dart';
import '../models/event_model.dart';

abstract class EventsRemoteDataSource {
  Future<List<EventModel>> getEvents({
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
    String? clubId,
  });

  Future<EventModel> getEventById(String id);

  Future<EventModel> createEvent({
    required String clubId,
    required String title,
    required String description,
    required String venue,
    required String category,
    required DateTime startDate,
    required DateTime endDate,
    required int capacity,
    List<String>? doorStaffIds,
    String? imageUrl,
    List<String>? galleryUrls,
    int? price,
    List<String>? speakers,
    String? organizerContact,
  });

  Future<void> deleteEvent(String eventId);

  Future<EventModel> updateEventStatus(String eventId, String status);

  Future<EventModel> updateEvent({
    required String eventId,
    String? title,
    String? description,
    String? venue,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    int? capacity,
    String? imageUrl,
    int? price,
    List<String>? speakers,
  });
}

class EventsRemoteDataSourceImpl implements EventsRemoteDataSource {
  final ApiClient _apiClient;

  EventsRemoteDataSourceImpl({required ApiClient apiClient})
      : _apiClient = apiClient;

  static String? _normalizeCategory(String? cat) {
    if (cat == null || cat.isEmpty || cat.toLowerCase() == 'tous') return null;
    final lower = cat.trim().toLowerCase();
    if (lower.startsWith('conc')) return 'concert';
    if (lower.startsWith('soir')) return 'soiree';
    if (lower.startsWith('conf')) return 'conference';
    if (lower.startsWith('sport')) return 'sport';
    if (lower.startsWith('fest')) return 'festival';
    if (lower.startsWith('form')) return 'formation';
    if (lower.startsWith('cere') || lower.startsWith('céré')) {
      return 'ceremonie';
    }
    if (lower.startsWith('tech')) return 'technology';
    if (lower.startsWith('acad')) return 'academic';
    if (lower.startsWith('cult') || lower.startsWith('art')) return 'arts';
    return lower;
  }

  @override
  Future<List<EventModel>> getEvents({
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
    String? clubId,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    final normalizedCategory = _normalizeCategory(category);
    if (normalizedCategory != null) {
      query['category'] = normalizedCategory;
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }
    if (clubId != null && clubId.isNotEmpty) {
      query['clubId'] = clubId;
    }

    final response = await _apiClient.get('/events', queryParameters: query);
    final data =
        response.data is Map ? (response.data as Map) : <String, dynamic>{};
    final list = data['events'] as List<dynamic>? ?? [];
    return list
        .whereType<Map>()
        .map((e) => EventModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Future<EventModel> getEventById(String id) async {
    final response = await _apiClient.get('/events/$id');
    final data =
        response.data is Map ? (response.data as Map) : <String, dynamic>{};
    final eventMap =
        data['event'] is Map ? (data['event'] as Map) : <String, dynamic>{};
    return EventModel.fromJson(Map<String, dynamic>.from(eventMap));
  }

  @override
  Future<EventModel> createEvent({
    required String clubId,
    required String title,
    required String description,
    required String venue,
    required String category,
    required DateTime startDate,
    required DateTime endDate,
    required int capacity,
    List<String>? doorStaffIds,
    String? imageUrl,
    List<String>? galleryUrls,
    int? price,
    List<String>? speakers,
    String? organizerContact,
  }) async {
    final body = {
      'clubId': clubId,
      'title': title,
      'description': description,
      'venue': venue,
      'category': category.toLowerCase(),
      'startDate': startDate.toUtc().toIso8601String(),
      'endDate': endDate.toUtc().toIso8601String(),
      'capacity': capacity,
      if (doorStaffIds != null && doorStaffIds.isNotEmpty)
        'doorStaffIds': doorStaffIds,
      if (imageUrl != null && imageUrl.isNotEmpty) 'imageUrl': imageUrl,
      if (galleryUrls != null && galleryUrls.isNotEmpty)
        'galleryUrls': galleryUrls,
      if (price != null && price >= 0) 'price': price,
      if (speakers != null && speakers.isNotEmpty) 'speakers': speakers,
      if (organizerContact != null && organizerContact.isNotEmpty)
        'organizerContact': organizerContact,
    };

    final response = await _apiClient.post('/events', data: body);
    final data =
        response.data is Map ? (response.data as Map) : <String, dynamic>{};
    final eventMap =
        data['event'] is Map ? (data['event'] as Map) : <String, dynamic>{};
    return EventModel.fromJson(Map<String, dynamic>.from(eventMap));
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    await _apiClient.delete('/events/$eventId');
  }

  @override
  Future<EventModel> updateEventStatus(String eventId, String status) async {
    final response = await _apiClient.put(
      '/events/$eventId',
      data: {'status': status},
    );
    final data = response.data is Map
        ? Map<String, dynamic>.from(response.data as Map)
        : <String, dynamic>{};
    final eventMap = data['event'] is Map
        ? Map<String, dynamic>.from(data['event'] as Map)
        : <String, dynamic>{};
    return EventModel.fromJson(eventMap);
  }

  @override
  Future<EventModel> updateEvent({
    required String eventId,
    String? title,
    String? description,
    String? venue,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    int? capacity,
    String? imageUrl,
    int? price,
    List<String>? speakers,
  }) async {
    final body = <String, dynamic>{
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (venue != null) 'venue': venue,
      if (category != null) 'category': category.toLowerCase(),
      if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
      if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      if (capacity != null) 'capacity': capacity,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (price != null) 'price': price,
      if (speakers != null) 'speakers': speakers,
    };

    final response = await _apiClient.put('/events/$eventId', data: body);
    final data =
        response.data is Map ? (response.data as Map) : <String, dynamic>{};
    final eventMap =
        data['event'] is Map ? (data['event'] as Map) : <String, dynamic>{};
    return EventModel.fromJson(Map<String, dynamic>.from(eventMap));
  }
}
