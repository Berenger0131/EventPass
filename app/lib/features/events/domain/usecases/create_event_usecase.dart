import '../../../../core/utils/result.dart';
import '../entities/event_entity.dart';
import '../repositories/events_repository.dart';

class CreateEventUseCase {
  final EventsRepository _repository;

  CreateEventUseCase(this._repository);

  Future<Result<EventEntity>> call({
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
  }) {
    return _repository.createEvent(
      clubId: clubId,
      title: title,
      description: description,
      venue: venue,
      category: category,
      startDate: startDate,
      endDate: endDate,
      capacity: capacity,
      doorStaffIds: doorStaffIds,
      imageUrl: imageUrl,
      galleryUrls: galleryUrls,
      price: price,
      speakers: speakers,
      organizerContact: organizerContact,
    );
  }
}
