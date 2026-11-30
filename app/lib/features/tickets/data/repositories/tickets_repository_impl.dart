import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/ticket_entity.dart';
import '../../domain/repositories/tickets_repository.dart';
import '../datasources/tickets_remote_datasource.dart';

class TicketsRepositoryImpl implements TicketsRepository {
  final TicketsRemoteDataSource _remoteDataSource;

  TicketsRepositoryImpl({required TicketsRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Result<List<TicketEntity>>> getMyTickets({String? status}) async {
    try {
      final tickets = await _remoteDataSource.getMyTickets(status: status);
      return Success(tickets);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Impossible de récupérer vos billets: $e');
    }
  }

  @override
  Future<Result<TicketEntity>> getTicketById(String id) async {
    try {
      final ticket = await _remoteDataSource.getTicketById(id);
      return Success(ticket);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Impossible de récupérer le billet: $e');
    }
  }

  @override
  Future<Result<TicketEntity>> bookTicket(String eventId,
      {String? paymentMethod, String? paymentReference}) async {
    try {
      final ticket = await _remoteDataSource.bookTicket(eventId,
          paymentMethod: paymentMethod, paymentReference: paymentReference);
      return Success(ticket);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur lors de la réservation: $e');
    }
  }

  @override
  Future<Result<void>> cancelTicket(String ticketId) async {
    try {
      await _remoteDataSource.cancelTicket(ticketId);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur lors de l\'annulation du billet: $e');
    }
  }

  @override
  Future<Result<void>> joinWaitlist(String eventId) async {
    try {
      await _remoteDataSource.joinWaitlist(eventId);
      return const Success(null);
    } on AppException catch (e) {
      return Failure(e.message, code: e.code);
    } catch (e) {
      return Failure('Erreur pour rejoindre la file d\'attente: $e');
    }
  }
}
