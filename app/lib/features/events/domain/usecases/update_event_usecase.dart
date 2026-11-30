import '../../../../core/utils/result.dart';
import '../entities/event_entity.dart';
import '../repositories/events_repository.dart';

class UpdateEventUseCase {
  final EventsRepository _repository;

  const UpdateEventUseCase(this._repository);

  Future<Result<EventEntity>> call({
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
  }) {
    return _repository.updateEvent(
      eventId: eventId,
      title: title,
      description: description,
      venue: venue,
      category: category,
      startDate: startDate,
      endDate: endDate,
      capacity: capacity,
      imageUrl: imageUrl,
      price: price,
      speakers: speakers,
    );
  }
}
