import '../../../../core/utils/result.dart';
import '../entities/event_entity.dart';

abstract class EventsRepository {
  Future<Result<List<EventEntity>>> getEvents({
    String? category,
    String? search,
    int page = 1,
    int limit = 20,
    String? clubId,
    bool forceRefresh = false,
  });

  Future<Result<EventEntity>> getEventById(String id);

  Future<Result<EventEntity>> createEvent({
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

  Future<Result<EventEntity>> updateEvent({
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

  Future<Result<void>> deleteEvent(String eventId);

  Future<Result<EventEntity>> updateEventStatus(
    String eventId,
    String status,
  );
}
