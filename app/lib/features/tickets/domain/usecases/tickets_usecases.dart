import '../../../../core/utils/result.dart';
import '../entities/ticket_entity.dart';
import '../repositories/tickets_repository.dart';

class GetMyTicketsUseCase {
  final TicketsRepository _repository;
  GetMyTicketsUseCase(this._repository);

  Future<Result<List<TicketEntity>>> call({String? status}) {
    return _repository.getMyTickets(status: status);
  }
}

class GetTicketByIdUseCase {
  final TicketsRepository _repository;
  GetTicketByIdUseCase(this._repository);

  Future<Result<TicketEntity>> call(String id) {
    return _repository.getTicketById(id);
  }
}

class BookTicketUseCase {
  final TicketsRepository _repository;
  BookTicketUseCase(this._repository);

  Future<Result<TicketEntity>> call(String eventId,
      {String? paymentMethod, String? paymentReference}) {
    return _repository.bookTicket(eventId,
        paymentMethod: paymentMethod, paymentReference: paymentReference);
  }
}

class CancelTicketUseCase {
  final TicketsRepository _repository;
  CancelTicketUseCase(this._repository);

  Future<Result<void>> call(String ticketId) {
    return _repository.cancelTicket(ticketId);
  }
}

class JoinWaitlistUseCase {
  final TicketsRepository _repository;
  JoinWaitlistUseCase(this._repository);

  Future<Result<void>> call(String eventId) {
    return _repository.joinWaitlist(eventId);
  }
}
