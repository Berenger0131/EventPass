import '../../../../core/utils/result.dart';
import '../entities/event_entity.dart';
import '../repositories/events_repository.dart';

class GetEventByIdUseCase {
  final EventsRepository _repository;

  GetEventByIdUseCase(this._repository);

  Future<Result<EventEntity>> call(String id) {
    return _repository.getEventById(id);
  }
}
