import '../../../../core/utils/result.dart';
import '../entities/ticket_entity.dart';

abstract class TicketsRepository {
  Future<Result<List<TicketEntity>>> getMyTickets({String? status});
  Future<Result<TicketEntity>> getTicketById(String id);
  Future<Result<TicketEntity>> bookTicket(String eventId,
      {String? paymentMethod, String? paymentReference});
  Future<Result<void>> cancelTicket(String ticketId);
  Future<Result<void>> joinWaitlist(String eventId);
}
